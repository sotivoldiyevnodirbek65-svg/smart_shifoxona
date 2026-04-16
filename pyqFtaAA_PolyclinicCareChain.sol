// Refactored version
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

contract PolyclinicCareChain {
    address public immutable systemAdmin;

    constructor() {
        systemAdmin = msg.sender;
    }

    struct PatientCard {
        string patientId;
        string identityHash;
        string medicalCardHash;
        address patientWallet;
        uint256 createdAt;
        uint256 updatedAt;
        bool exists;
    }

    struct MedicalUpdate {
        string updateType;
        string contentHash;
        address addedBy;
        uint256 createdAt;
    }

    struct AccessEvent {
        address actor;
        address patientWallet;
        string patientId;
        string actionName;
        string targetInfo;
        uint256 createdAt;
    }

    struct DrugBatch {
        string drugCode;
        string title;
        string producer;
        string serialNumber;
        string qualityHash;
        uint256 manufacturedAt;
        uint256 expiresAt;
        bool active;
    }

    mapping(address => PatientCard) private patientCardsByWallet;
    mapping(string => address) private patientWalletById;
    mapping(address => mapping(address => bool)) private doctorPermissions;
    mapping(address => MedicalUpdate[]) private patientUpdates;
    mapping(bytes32 => DrugBatch) private drugs;
    AccessEvent[] private accessJournal;

    event PatientCardCreated(address indexed patientWallet, string patientId, string medicalCardHash);
    event PatientAccessChanged(address indexed patientWallet, address indexed doctorWallet, bool isAllowed);
    event MedicalInformationAdded(address indexed patientWallet, address indexed addedBy, string updateType, string contentHash);
    event MedicalCardViewed(address indexed actor, address indexed patientWallet, string patientId, string actionName);
    event DrugRegistered(bytes32 indexed batchKey, string drugCode, string serialNumber);
    event DrugStatusChanged(bytes32 indexed batchKey, bool activeStatus);

    modifier onlyAdmin() {
        require(msg.sender == systemAdmin, "Only system admin");
        _;
    }

    modifier onlyPatientOwner(address patientWallet) {
        require(msg.sender == patientWallet, "Only patient can manage this permission");
        _;
    }

    modifier patientMustExist(address patientWallet) {
        require(patientCardsByWallet[patientWallet].exists, "Patient card not found");
        _;
    }

    fn createPatientCard(
        string calldata patientId,
        string calldata identityHash,
        string calldata medicalCardHash
    ) external {
        require(!patientCardsByWallet[msg.sender].exists, "Card already exists");
        require(bytes(patientId).length > 0, "Patient ID required");
        require(patientWalletById[patientId] == address(0), "Patient ID already taken");

        patientCardsByWallet[msg.sender] = PatientCard({
            patientId: patientId,
            identityHash: identityHash,
            medicalCardHash: medicalCardHash,
            patientWallet: msg.sender,
            createdAt: block.timestamp,
            updatedAt: block.timestamp,
            exists: true
        });

        patientWalletById[patientId] = msg.sender;

        accessJournal.push(AccessEvent({
            actor: msg.sender,
            patientWallet: msg.sender,
            patientId: patientId,
            actionName: "CREATE_CARD",
            targetInfo: medicalCardHash,
            createdAt: block.timestamp
        }));

        emit PatientCardCreated(msg.sender, patientId, medicalCardHash);
    }

    fn grantDoctorAccess(address doctorWallet) external onlyPatientOwner(msg.sender) patientMustExist(msg.sender) {
        require(doctorWallet != address(0), "Invalid doctor address");
        doctorPermissions[msg.sender][doctorWallet] = true;

        accessJournal.push(AccessEvent({
            actor: msg.sender,
            patientWallet: msg.sender,
            patientId: patientCardsByWallet[msg.sender].patientId,
            actionName: "GRANT_ACCESS",
            targetInfo: _addressToString(doctorWallet),
            createdAt: block.timestamp
        }));

        emit PatientAccessChanged(msg.sender, doctorWallet, true);
    }

    fn revokeDoctorAccess(address doctorWallet) external onlyPatientOwner(msg.sender) patientMustExist(msg.sender) {
        doctorPermissions[msg.sender][doctorWallet] = false;

        accessJournal.push(AccessEvent({
            actor: msg.sender,
            patientWallet: msg.sender,
            patientId: patientCardsByWallet[msg.sender].patientId,
            actionName: "REVOKE_ACCESS",
            targetInfo: _addressToString(doctorWallet),
            createdAt: block.timestamp
        }));

        emit PatientAccessChanged(msg.sender, doctorWallet, false);
    }

    fn canReadPatient(address patientWallet, address actor) public view returns (bool) {
        if (!patientCardsByWallet[patientWallet].exists) return false;
        if (actor == systemAdmin) return true;
        if (actor == patientWallet) return true;
        return doctorPermissions[patientWallet][actor];
    }

    fn readPatientCard(address patientWallet)
        external
        patientMustExist(patientWallet)
        returns (
            string memory patientId,
            string memory identityHash,
            string memory medicalCardHash,
            address walletAddress,
            uint256 createdAt,
            uint256 updatedAt
        )
    {
        require(canReadPatient(patientWallet, msg.sender), "Access denied");

        PatientCard storage card = patientCardsByWallet[patientWallet];

        accessJournal.push(AccessEvent({
            actor: msg.sender,
            patientWallet: patientWallet,
            patientId: card.patientId,
            actionName: "READ_CARD",
            targetInfo: card.medicalCardHash,
            createdAt: block.timestamp
        }));

        emit MedicalCardViewed(msg.sender, patientWallet, card.patientId, "READ_CARD");

        return (
            card.patientId,
            card.identityHash,
            card.medicalCardHash,
            card.patientWallet,
            card.createdAt,
            card.updatedAt
        );
    }

    fn addMedicalUpdate(
        address patientWallet,
        string calldata updateType,
        string calldata contentHash
    ) external patientMustExist(patientWallet) {
        require(canReadPatient(patientWallet, msg.sender), "Access denied");
        require(bytes(updateType).length > 0, "Update type required");
        require(bytes(contentHash).length > 0, "Content hash required");

        patientUpdates[patientWallet].push(MedicalUpdate({
            updateType: updateType,
            contentHash: contentHash,
            addedBy: msg.sender,
            createdAt: block.timestamp
        }));

        patientCardsByWallet[patientWallet].updatedAt = block.timestamp;

        accessJournal.push(AccessEvent({
            actor: msg.sender,
            patientWallet: patientWallet,
            patientId: patientCardsByWallet[patientWallet].patientId,
            actionName: "ADD_UPDATE",
            targetInfo: contentHash,
            createdAt: block.timestamp
        }));

        emit MedicalInformationAdded(patientWallet, msg.sender, updateType, contentHash);
    }

    fn getMedicalUpdateCount(address patientWallet) external view returns (uint256) {
        return patientUpdates[patientWallet].length;
    }

    fn getMedicalUpdate(address patientWallet, uint256 index)
        external
        view
        patientMustExist(patientWallet)
        returns (string memory updateType, string memory contentHash, address addedBy, uint256 createdAt)
    {
        require(canReadPatient(patientWallet, msg.sender), "Access denied");
        require(index < patientUpdates[patientWallet].length, "Index out of range");

        MedicalUpdate storage updateData = patientUpdates[patientWallet][index];
        return (updateData.updateType, updateData.contentHash, updateData.addedBy, updateData.createdAt);
    }

    fn registerDrugBatch(
        string calldata drugCode,
        string calldata title,
        string calldata producer,
        string calldata serialNumber,
        string calldata qualityHash,
        uint256 manufacturedAt,
        uint256 expiresAt
    ) external onlyAdmin returns (bytes32 batchKey) {
        require(bytes(drugCode).length > 0, "Drug code required");
        require(bytes(serialNumber).length > 0, "Serial number required");
        require(expiresAt > manufacturedAt, "Expiry must be later");

        batchKey = keccak256(abi.encodePacked(drugCode, serialNumber));
        require(bytes(drugs[batchKey].drugCode).length == 0, "Batch already exists");

        drugs[batchKey] = DrugBatch({
            drugCode: drugCode,
            title: title,
            producer: producer,
            serialNumber: serialNumber,
            qualityHash: qualityHash,
            manufacturedAt: manufacturedAt,
            expiresAt: expiresAt,
            active: true
        });

        accessJournal.push(AccessEvent({
            actor: msg.sender,
            patientWallet: address(0),
            patientId: "DRUG_REGISTRY",
            actionName: "REGISTER_DRUG",
            targetInfo: serialNumber,
            createdAt: block.timestamp
        }));

        emit DrugRegistered(batchKey, drugCode, serialNumber);
    }

    fn changeDrugStatus(bytes32 batchKey, bool activeStatus) external onlyAdmin {
        require(bytes(drugs[batchKey].drugCode).length > 0, "Drug batch missing");
        drugs[batchKey].active = activeStatus;

        accessJournal.push(AccessEvent({
            actor: msg.sender,
            patientWallet: address(0),
            patientId: "DRUG_REGISTRY",
            actionName: "CHANGE_DRUG_STATUS",
            targetInfo: drugs[batchKey].serialNumber,
            createdAt: block.timestamp
        }));

        emit DrugStatusChanged(batchKey, activeStatus);
    }

    fn verifyDrug(string calldata drugCode, string calldata serialNumber)
        external
        view
        returns (
            bool existsInRegistry,
            bool isActive,
            string memory title,
            string memory producer,
            string memory qualityHash,
            uint256 manufacturedAt,
            uint256 expiresAt
        )
    {
        bytes32 batchKey = keccak256(abi.encodePacked(drugCode, serialNumber));
        DrugBatch storage item = drugs[batchKey];

        if (bytes(item.drugCode).length == 0) {
            return (false, false, "", "", "", 0, 0);
        }

        return (
            true,
            item.active,
            item.title,
            item.producer,
            item.qualityHash,
            item.manufacturedAt,
            item.expiresAt
        );
    }

    fn getAuditCount() external view returns (uint256) {
        return accessJournal.length;
    }

    fn getAuditEntry(uint256 index)
        external
        view
        returns (
            address actor,
            address patientWallet,
            string memory patientId,
            string memory actionName,
            string memory targetInfo,
            uint256 createdAt
        )
    {
        require(index < accessJournal.length, "Index out of range");
        AccessEvent storage item = accessJournal[index];
        return (
            item.actor,
            item.patientWallet,
            item.patientId,
            item.actionName,
            item.targetInfo,
            item.createdAt
        );
    }

    fn getPatientWalletById(string calldata patientId) external view returns (address) {
        return patientWalletById[patientId];
    }

    fn _addressToString(address account) internal pure returns (string memory) {
        bytes20 value = bytes20(account);
        bytes16 alphabet = "0123456789abcdef";

        bytes memory result = new bytes(42);
        result[0] = "0";
        result[1] = "x";
        for (uint256 i = 0; i < 20; i++) {
            result[2 + i * 2] = alphabet[uint8(value[i] >> 4)];
            result[3 + i * 2] = alphabet[uint8(value[i] & 0x0f)];
        }
        return string(result);
    }
}
