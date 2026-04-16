// Refactored version
# Domlaga topshirish uchun birma-bir bajarish tartibi

## 1-qadam
`docs/LOYIHA_REJASI_UZ.md` faylini o'qing. Bu loyiha maqsadi va modullarini tushuntiradi.

## 2-qadam
`contracts/PolyclinicCareChain.sol` kontraktini ko'rsating.
Domlaga quyidagilarni aytasiz:
- bemor karta yaratadi
- shifokor ruxsat bilan o'qiydi
- bemor ruxsat beradi yoki bekor qiladi
- tashxis hash ko'rinishida qo'shiladi
- dori registri orqali verifikatsiya qilinadi
- audit jurnal harakatni saqlaydi

## 3-qadam
Lokal deploy:
- `npm install`
- `npx hardhat compile`
- `npx hardhat node`
- yangi terminalda `npx hardhat run scripts/deploy.js --network localhost`

## 4-qadam
`frontend/index.html` faylini oching.
MetaMask orqali localhost 8545 tarmoqqa ulaning.

## 5-qadam
Demo ko'rsatish ketma-ketligi:
1. Wallet ulash
2. Bemor kartasini yaratish
3. Shifokorga ruxsat berish
4. Tashxis qo'shish
5. Dori tekshirish
6. Audit sonini ko'rsatish

## 6-qadam
GitHub repoga yuklash
Hamma fayllarni bitta repo ichida `poliklinika-blockchain/` papkasiga joylang.

## 7-qadam
Free hosting
- Vercel: repo ulab deploy
- Render: static site sifatida `frontend/` papkani publish qilish
