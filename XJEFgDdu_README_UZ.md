// Refactored version
# Poliklinika uchun blockchain tizimi

Bu loyiha poliklinika bemorlari bilan ishlovchi tizimning blockchain asosidagi amaliy namunasi hisoblanadi. Kontrakt ichida bemorning elektron tibbiy kartasi uchun hash saqlanadi, bemor qaysi shifokorga ma'lumotlarini ochishni belgilaydi, yangi tashxis yoki davolanish ma'lumotlari qo'shiladi, dori haqiqiyligi tekshiriladi va har bir kirish audit jurnaliga yoziladi.

## Topshiriqlar bo'yicha bajarilgan qismlar

1. **Loyiha rejasi tuzildi**  
   `docs/LOYIHA_REJASI_UZ.md`

2. **Bemorning elektron tibbiy kartasi yaratildi va blockchain'da saqlandi**  
   `createPatientCard()`

3. **Shifokor yoki ruxsat berilgan foydalanuvchi ma'lumotlarni o'qiy oladi**  
   `readPatientCard()`

4. **Bemor qaysi shifokorga ochishni belgilaydi**  
   `grantDoctorAccess()` va `revokeDoctorAccess()`

5. **Dorining haqiqiyligi blockchain orqali tekshiriladi**  
   `registerDrugBatch()` va `verifyDrug()`

6. **Yangi tashxis yoki davolanish ma'lumotlari qo'shiladi**  
   `addMedicalUpdate()`

7. **Kim, qachon, nimaga kirgani kuzatiladi**  
   `getAuditEntry()` va audit eventlar

## Muhim izoh

Maxfiylik uchun blockchain ichida to'liq tibbiy matn emas, balki:
- identifikatsiya hash
- elektron karta hash
- tashxis yoki davolanish hash

saqlanadi. Real loyihada fayllar IPFS yoki shifrlangan serverda saqlanadi, blockchain esa isbot va audit qatlami bo'lib xizmat qiladi.

## Lokal ishga tushirish

```bash
npm install
npx hardhat compile
npx hardhat node
```

Yangi terminalda:

```bash
npx hardhat run scripts/deploy.js --network localhost
```

Keyin `frontend/index.html` faylini browserda oching.

## Sepolia testnetga deploy

1. `.env.example` fayldan `.env` yarating
2. `SEPOLIA_RPC_URL` va `PRIVATE_KEY` ni kiriting
3. Quyidagini ishga tushiring:

```bash
npx hardhat run scripts/deploy.js --network sepolia
```

## Free serverga joylash

Frontend statik bo'lgani uchun uni Render Static Site yoki Vercel orqali GitHub repozitoriyadan bepul deploy qilish mumkin. Render hujjatlarida static sites bepul deploy qilinishi yozilgan, Vercel esa Git repo yoki CLI orqali deployni qo'llab-quvvatlaydi. Railway ham statik saytlar uchun zero-config deploy imkonini ko'rsatadi, lekin uning pricing sahifasida free rejada trial va limitlar bor. Shu sababli ushbu loyiha uchun eng sodda variant Render yoki Vercel hisoblanadi.
