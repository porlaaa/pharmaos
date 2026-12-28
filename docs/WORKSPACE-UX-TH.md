# PharmaOS — พื้นที่ทำงานและการเริ่มต้นจากข้อมูลว่าง

## การใช้งาน

เลือก **พื้นที่ทำงาน** จาก Sidebar บน Web หรือเมนูเริ่มต้น Expo:

| พื้นที่ | งานหลัก |
|---|---|
| ร้านยาในเครือ | ขายหน้าร้าน (Web เท่านั้น), ประวัติขาย, ลูกค้า, ทะเบียนและคลัง, จัดซื้อ, การเงินและรายงาน |
| ศูนย์กลางกระจายสินค้า | ทะเบียนสินค้า, คลัง, จัดซื้อและตรวจรับ, ขายส่งและลูกค้า, การเงินและรายงาน |
| บริหารกลุ่มกิจการ | ข้อมูลนิติบุคคล, ประวัติใบอนุญาต, สาขา, พนักงาน, สิทธิ์, การเงินและรายงานที่มีสิทธิ์ |

พื้นที่ทำงานเป็นตัวกรอง Navigation เท่านั้น ไม่สลับ tenant, สาขา, นิติบุคคล, สิทธิ์ หรือประเภทใบอนุญาตโดยอัตโนมัติ ข้อมูลที่แสดงยังอยู่ในกิจการและสาขาที่ API อนุญาต ณ ขณะนั้น ไม่ใช่รายงานรวมหลายบริษัท เมนูจะแสดงตาม permission เดิม และการเข้าถึง API ยังคงบังคับ RBAC/RLS เดิม

## สร้างใบสั่งซื้อจากร้านใหม่

1. เลือก จัดซื้อ → เพิ่มใบสั่งซื้อ หรือใช้ปุ่มเริ่มต้นจาก Dashboard
2. เลือกคลังและผู้จำหน่าย หากไม่มี ให้กด **+ เพิ่มผู้จำหน่ายใหม่** ระบุรหัสและชื่อ ผู้จำหน่ายที่บันทึกจะถูกเลือกในร่างใบสั่งซื้อ
3. กด **สแกนหน่วยซื้อ** กล้องหรือกรอกรหัสด้วยตนเอง หากพบรหัส ระบบเลือกหน่วยบรรจุเดิม หากไม่พบและมี permission catalog จะเปิดฟอร์มลงทะเบียน พร้อม SKU เริ่มต้นจากบาร์โค้ด (แก้ไขได้) และบาร์โค้ดที่สแกน
4. ตรวจสอบชื่อ หมวดหมู่ หน่วยฐาน และสถานะยา จากฉลากจริงก่อนบันทึก เลือกจำนวนและราคาซื้อ ข้อมูลผู้จำหน่าย คลัง และรายการอื่นยังอยู่ในร่างเดิม หากยกเลิกการลงทะเบียน ร่างเดิมไม่ถูกส่ง
5. บันทึกใบสั่งซื้อ อนุมัติ และตรวจรับตามขั้นตอนเดิม การลงทะเบียนหรือสร้าง PO ไม่เพิ่มสต็อก

การสแกนรับสินค้ารายชิ้นและรับแบบหลายลัง: บาร์โค้ดที่ไม่พบสามารถลงทะเบียนได้ แต่ **ไม่สามารถเพิ่มรายการที่ไม่ได้รับอนุมัติใน PO เดิมเข้าสต็อก** ต้องจัดทำเอกสารจัดซื้อให้ถูกต้องก่อนตรวจรับ หากพบว่าสินค้าเดิมมีบาร์โค้ดบรรจุภัณฑ์ใหม่ ให้ตรวจสอบทะเบียนหน่วยและผูกบาร์โค้ดกับสินค้าเดิมผ่านโมดูลสินค้า ไม่ควรสร้างสินค้าซ้ำ

## การนำไปใช้ทางเทคนิค

- Shared navigation: `frontend/src/navigation.ts` (workspace, group, permission) → Web shell และ `mobile/build.mjs` → Expo launcher และ WebView
- `frontend/src/main.tsx`, `dashboard.tsx`, `work.tsx`: กลุ่มเมนูและปุ่มเริ่มต้น, กรองตาม permission, ใช้ route เดิม
- `frontend/src/forms.tsx`, `BatchReceiving.tsx`: เปิดฟอร์มย่อยโดยไม่ unmount ร่างหลัก; ใช้ API เดิม `GET products/scan`, `POST products/scan-register`, `POST suppliers`, `POST purchases`; unique constraint ต่อ org และ idempotency เดิมป้องกันรายการซ้ำ
- `frontend/src/style.css`: จำกัดขนาด modal และซ่อน file input ที่ใช้ในการสแกน ให้ไม่กว้างเกินหน้าจอ
- `mobile/App.tsx`, `Management.tsx`: Workspace launcher และส่งค่าเริ่มต้นเข้า WebView; API allowlist และการห้ามขายหน้าร้านเดิมไม่เปลี่ยน
- ไม่มี migration, seed, reset, เปลี่ยน role, เปลี่ยน AWS หรือเปลี่ยนรูปแบบ API จากงาน UX รอบนี้

## ขอบเขตที่ยังไม่ใช่ Production

- ยังไม่มีการเชื่อม tenant หลายบริษัทเป็น Business Group จริง, การสั่งซื้อข้ามนิติบุคคลแบบ PO/SO อัตโนมัติ หรือบัญชีรวมข้ามกิจการ
- โมดูลข.ย. และข้อมูลใบอนุญาตใช้ความสามารถ/สถานะร่างเดิม ไม่ใช่การรับรองตามกฎหมาย ไม่เพิ่มแบบฟอร์มราชการโดยไม่มีหลักฐาน
- การทดสอบกล้องบน iPhone จริงต้องตรวจเพิ่มเติม การทดสอบ browser ใช้รหัสจากภาพ/กรอกเองและ Expo Web bridge
- รหัสใหม่ที่เป็นหน่วยบรรจุของสินค้าที่มีอยู่แล้วต้องเลือกหน่วยเดิม/เพิ่มบาร์โค้ดผ่านทะเบียน ไม่อนุมานการจับคู่เอง

## คำสั่งทดสอบ

```powershell
cd D:\pharmaos\frontend
npm run lint
npm run typecheck
npm test
npm run build
npm run e2e
cd ..\backend
npm run lint
npm run typecheck
npm test
npm run spec
cd ..\mobile
npm run lint
npm run typecheck
npm run build
npm test
npm run test:scanner
```

ทดสอบด้วยฐานข้อมูลแยกชั่วคราวเท่านั้น ไม่เปิด local bootstrap กับฐานใช้งานจริง

## ผลตรวจจริง 26 ธันวาคม 2569

| ชุดทดสอบ | ผล |
|---|---|
| Web lint, typecheck, production build | ผ่าน |
| Web Vitest | 8/8 ผ่าน |
| Playwright ทั้ง workflow ข้อมูลว่างและข้อมูลสมมติ | 2/2 ผ่าน รวมผู้จำหน่ายใหม่, บาร์โค้ดใหม่, PO, สแกนรับทั้งรายชิ้นและหลายลัง, ไม่รับรายการนอก PO, สแกนจากภาพ/กล้องจำลอง |
| Backend lint, typecheck, build, Jest, spec | ผ่าน 34/34 tests รวม duplicate barcode, idempotency, ข้ามองค์กร, ข้ามสาขา, stock และ financial rollback |
| Expo lint, typecheck, iOS export | ผ่าน |
| Expo Web export และ shared browser test | ผ่านการทดสอบหลังแก้ test harness; 11 โมดูล / 89 แท็บ, ไม่มี load error, inline supplier/product registration ใน PO, ตรวจรับ, จำกัดสิทธิ์ cashier, tenant override ถูกปฏิเสธ |
| Expo scanner event gate | ผ่าน |
| HTTPS loopback 8443 ด้วย CA ที่เชื่อถือ (test harness) | ผ่าน |

Vite build มี warning จาก annotation ใน dependency Zod แต่ build สำเร็จ ไม่ได้อัปเกรดหรือแก้ dependency นี้ รอบแรกของ Mobile shared test หยุดเพราะ test harness เรียก waitForTimeout บน FrameLocator ซึ่งไม่รองรับ แก้ให้เรียกบน Page แล้วรัน shared test ด้วย Expo Web export ที่สร้างในรอบนี้จนผ่าน ไม่ใช่ผลจาก iPhone จริง
