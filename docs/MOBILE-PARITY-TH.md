# PharmaOS Mobile · รายงานการพัฒนาและตรวจรับ

**ผลที่ยืนยันได้ ณ 25 ธันวาคม 2569** เปิดครบ 11 โมดูลและ 85 แท็บใน Expo Web ที่ขนาด 390 × 844 กับบัญชีผู้ดูแล ผ่านชุดทดสอบ Mobile, Web และ Backend ที่ระบุด้านล่าง ไม่มีข้อผิดพลาด API ในรอบเปิดแท็บของผู้ดูแล ยังไม่รับรองผลครบทุก workflow หรือการใช้งานบนอุปกรณ์จริง

[รายละเอียดรายแท็บและสิทธิ์](MOBILE-TABS-TH.md) · [รายการ API](../mobile/routes.json) · [วิธีเปิดและตรวจบน iPhone](../mobile/README.md)

## เพิ่มเติม 26 ธันวาคม 2569 — Smart Receiving / Multi-Company metadata

ตรวจสอบใหม่ด้วย Expo Web: ผ่าน 11 modules / 89 tabs (ไม่มี failed tabs)
รวมรับสินค้าหลายรายการตามใบส่งสินค้าและเปิดประวัติเอกสาร, สิทธิ์ข้ามสาขา/
องค์กร, scanner event gate, HTTPS 8443 loopback, lint/typecheck และ iOS export.
Mobile shared suite ผ่านหลังแก้ test locator และอัปเดตจำนวนแท็บจาก 85 เป็น 89.
ยังไม่ได้ทดสอบกล้อง/เลือกไฟล์ OCR บน iPhone จริงและไม่ได้เรียก AI จริง.
ดู [รายงาน Multi-Company](MULTI-COMPANY-DISTRIBUTION-TH.md).

## ตารางเทียบ Web กับ Mobile

อ้างอิง frontend/src/main.tsx, navigation.ts, registry.ts, work.tsx, forms.tsx, dashboard.tsx, pos.tsx และ backend/openapi.json การพัฒนารอบนี้ต่อจาก Mobile แบบผสมที่มีอยู่แล้ว ไม่เขียนแอปใหม่ ตรวจและแก้ช่องว่างจากการทดสอบจริง

| Web | สิทธิ์หน้า | หน้าจอและงานที่เชื่อมแล้ว |
|---|---|---|
| / | read | ภาพรวม กราฟ แจ้งเตือน สาขา บัญชี |
| sales | pos | บิล ใบเสร็จ คืน อนุมัติยา กะ เครื่องขาย ยกเว้นกลับไปขายปลีก |
| products | read | สินค้า แก้ไข นำเข้า หน่วย ราคา บาร์โค้ด ฉลาก ข้อมูลยา |
| inventory | inventory | คงเหลือ ล็อต ขอเบิก ตรวจนับ กัก โอน คลัง จุดสั่งซื้อ |
| purchases | purchase | ขอซื้อ สั่งซื้อ อนุมัติ รับ คืน ผู้จำหน่าย |
| wholesale | wholesale | สั่งขายส่ง พักและเปิดบิลส่ง จัด ส่ง วงเงิน ลูกหนี้ รับชำระ |
| customers | customers | ลูกค้า กลุ่ม |
| finance | finance | เจ้าหนี้ ใบลดหนี้ ชำระ รายรับรายจ่าย ผลประกอบการ |
| reports | report | รายงานตาม registry ตัวกรอง CSV พิมพ์ |
| admin | admin | บัญชี สิทธิ์ บทบาท สาขาพนักงาน ประวัติ |
| settings | admin | สาขา แจ้งเตือน เครื่องขาย |

## วิธีเชื่อมและขอบเขต

คง Expo แบบผสมเพื่อให้หน้าจอและเงื่อนไขธุรกิจเปลี่ยนตาม Web ได้ แอปคงหน้าเข้าสู่ระบบ เลือกสาขา ค้นหา และเพิ่มสินค้าด่วนแบบ React Native เพิ่มเมนูทางลัดของทุกโมดูลที่ผู้ใช้มีสิทธิ์ โดยสร้างจาก `navigation.ts` ซึ่งเป็นรายการเดียวกับ Web กด **เปิดภาพรวมพื้นที่ทำงาน** เพื่อเข้าสู่หน้าภาพรวมได้เช่นเดิม ใช้ Vite รวมหน้าบริหารจาก frontend ไว้ในแอปด้วยโหมด mobile ใช้ MemoryRouter ภายใน WebView บนเครื่อง และ iframe แบบ sandbox ใน Expo Web เมื่อแก้ Web ให้สร้าง bundle ใหม่ด้วย npm start ใน mobile

ฟอร์ม รายละเอียดเอกสาร ค้นหา ตัวกรอง แบ่งหน้า สถานะกำลังโหลด ไม่มีข้อมูล ข้อผิดพลาด และขั้นยืนยันใช้ส่วนประกอบเดิม ในหน้าจอแคบแสดงข้อมูลแถวเป็นการ์ดและเพิ่มพื้นที่กด ปุ่มสแกนจากสินค้า หน่วยซื้อ รับสินค้า สต็อก และขายส่งเรียก Expo Camera หรือกรอกบาร์โค้ดด้วยตนเองได้จากหน้าต่างเดียวกัน การพิมพ์ใช้ Expo Print พร้อมแปลง canvas บาร์โค้ดเป็นภาพ ส่วน CSV ใช้ไฟล์ชั่วคราวและหน้าต่างแชร์ของระบบ

ไม่มีเมนูหรือเส้นทาง /pos ใน Mobile งานขายส่งเปิดผ่าน /order ใช้ฟอร์มขายเดิมในโหมดขายส่งเท่านั้น ต้องมี wholesale และ pos จึงเปิดฟอร์มได้ ประวัติยังใช้สิทธิ์ pos และเปิดบิลพักต่อได้เฉพาะขายส่ง การอนุมัติยาและคืนรายการยังใช้สิทธิ์ pharmacy และ returns ตาม Web ไม่เปิดทางให้ยืนยันการรับ QR จากอุปกรณ์

## API และการแยกข้อมูล

ไม่มี endpoint ใหม่หรือแก้ไข ไม่มี migration หรือการเปลี่ยน AWS ใช้ NestJS, JWT, PostgreSQL, Zod, RBAC, transaction และ audit เดิม ตรวจ backend/src/app.ts, auth.ts, core.ts และโมดูลธุรกิจร่วมกับ OpenAPI และ database/schema.sql ไม่มีการเข้าฐานข้อมูลจากแอปโดยตรง

- รายการอนุญาตใน mobile/routes.json ผูกกับ /api/v1 รวม GET 94, POST 74, PATCH 2, DELETE 1 ตรวจชื่อและ method กับ OpenAPI ตอน build จำนวนนี้แสดงขอบเขตที่อนุญาต ไม่ใช่จำนวนที่ทดสอบสำเร็จทุกกรณี
- เข้าสู่ระบบด้วย auth/login, auth/me, auth/refresh, auth/logout และเปลี่ยนรหัสผ่านด้วย auth/password ส่วน JWT และ refresh token อยู่ในหน่วยความจำของ React Native ไม่ส่งเข้า WebView หน้าบริหารขอเฉพาะ profile และข้อมูล API เมื่อพบ 401 หลายคำขอใช้การหมุนโทเคนร่วมกัน
- แอปใช้สาขาจาก auth/me ส่ง X-Branch-Id ของสาขาที่เลือกและ Idempotency-Key เดิมเมื่อส่งซ้ำหลัง refresh เปลี่ยนสาขาแล้วสร้างหน้าบริหารใหม่ ระบบฝั่งเซิร์ฟเวอร์ตรวจ actor, org, branch และสิทธิ์จากบัญชีจริง คงข้อยกเว้นคลังกลางตาม Web เช่น transfers และรายงานเทียบสาขาต้องมี central เพิ่มเติม
- เพิ่มการรีเฟรชสิทธิ์และสาขาจาก `auth/me` โดยไม่ต้องกรอกรหัสผ่านใหม่ และตรวจรูปแบบ method, path, body และ Idempotency-Key ก่อน relay คำขอจากหน้าบริหาร ไม่ถือว่าการตรวจ UI หรือ bridge แทน Backend RBAC บัญชีต้องมี `read` สำหรับ `workspace` เหมือน Web; บัญชี custom ที่ไม่มีสิทธิ์นี้จะแสดงคำอธิบายแทนการเปิดหน้าบริหารที่โหลดไม่ได้
- แก้ `products/validate-import` และ `products/import` ให้ใช้ Idempotency-Key ต่างกันตามขั้นตอน แต่คงคีย์เดิมเมื่อ retry ขั้นตอนเดิม แก้ปุ่ม `admin/disable` ให้ส่ง `user_id` ตาม Zod schema และซ่อนการระงับบัญชีตนเองตามข้อห้ามเดิมของ Backend
- รายการ GET และ POST ทั่วไปอยู่ในตารางรายแท็บ การแก้ไขใช้ PATCH products และ suppliers การเก็บสินค้าถาวรใช้ DELETE products ผ่านฟอร์มยืนยัน ไม่มีการเพิ่มปุ่มลบทั่วไปในเอกสารที่ Web ไม่รองรับ
- งานตามสถานะใช้ purchases/approve, purchases/receive, purchases/return, purchases/request-order, inventory/request-transfer, transfers/approve, transfers/receive, transfers/loss, transfers/cancel, inventory/reserve, inventory/release, inventory/adjust, inventory/count, inventory/approve-count, inventory/recall และ inventory/dispose
- การขายและการเงินใช้ pos/sales เฉพาะ GET, pos/receipt, pos/returns, medicine/approve, cash/open, cash/close, wholesale/orders, wholesale/picking, wholesale/deliveries, payments, payments/customer, payables และ payables/payments การตรวจราคาส่งใช้ pos/validate โดยบังคับ wholesale ส่วน pos/checkout และ pos/qr ในหน้าบริหารใช้เฉพาะ ID ขายส่งที่ได้รับจากการสร้างออเดอร์หรืออ่านใบเสร็จ
- ฝั่ง Mobile ไม่มี POST pos/sales หรือ POST pos/suspend ในรายการอนุญาต การจำกัดนี้เป็นขอบเขตของแอปและ proxy เดโม ไม่เปลี่ยนสิทธิ์เดิมของผู้ใช้ Web ที่เรียก Backend โดยตรง

## ผลทดสอบ

ใช้ PostgreSQL ชั่วคราวของ backend/scripts/local.cjs บน Windows แยกจากข้อมูลเดิม ทุกการเขียนของชุดทดสอบทำในคลัสเตอร์ชั่วคราว

| ชุดตรวจ | ผลและสิ่งที่ตรวจ |
|---|---|
| Backend | npm run lint, typecheck, npm test และ npm run spec ผ่าน 28/28 รวม build การแยกสาขาและองค์กร การส่งซ้ำ แข่งขันตัดสต็อก ล็อตถูกบล็อก ปัดเศษ rollback และ QR รอยืนยัน ไฟล์สเปกที่สร้างไม่ต่างจากเดิม |
| Web | lint, typecheck, build, Vitest 6/6 และ Playwright E2E 1/1 ผ่าน รวมการขายปลีกเดิม |
| Mobile | lint, typecheck, Expo export iOS ผ่าน สร้าง Hermes bundle ได้ เป็นการ export ยังไม่ได้สร้าง IPA หรือลงเครื่อง; Expo install --check ใน offline mode รายงาน dependencies up to date แต่เตือนว่าการตรวจออฟไลน์ไม่สมบูรณ์ |
| Mobile npm test | ผ่าน (exit 0) Expo Web + Chromium เปิดหน้าภาพรวมและ 85 แท็บ ตรวจ active tab และข้อผิดพลาดในตาราง ผล `Management modules and tabs 11 85 []` ไม่มีการส่ง POST สร้างบิลปลีกหรือพักบิลปลีก |
| Native launcher / bridge | 11 ทางลัดสำหรับผู้ดูแล, 3 ทางลัดสำหรับ cashier, เข้าหน้าสินค้าโดยตรง, กรอกบาร์โค้ด DEMO-1 และเปิดรายละเอียดผ่าน bridge; ปฏิเสธ pos/sales, pos/suspend, pos/checkout และ pos/qr ที่ไม่มี ID ขายส่งที่ตรวจแล้ว และ pos/validate ที่ไม่ใช่ขายส่ง |
| สินค้าและ audit | สร้างจาก Expo จำลองการตอบกลับขาดและ 401 ใช้คีย์เดิม ได้สินค้า หน่วย และ audit สร้างอย่างละหนึ่ง Web แก้ไขแล้ว Expo เห็นข้อมูลเดียวกัน จากนั้นแก้กลับจากหน้าบริหาร ตรวจ ID และ audit |
| นำเข้าและเก็บถาวร | JSON 1 รายการผ่านขั้น validate และ import ด้วยคีย์แยกกัน จากนั้นเก็บถาวร ตรวจ `archived_at` ในสินค้าเดิมแทนการลบแถว |
| จัดซื้อ | สร้างใบสั่งซื้อ อนุมัติ รับบางส่วน 2 จาก 10 ตรวจล็อตที่สร้างในฐานชั่วคราว |
| ขายส่ง | เลือกลูกค้า กรอกบาร์โค้ด DEMO-1 ตรวจราคา พัก เปิดต่อจากประวัติ รับเงินสด ตรวจใบเสร็จและสถานะ posted ที่มี wholesale_id |
| ลูกค้า | สร้างกลุ่มลูกค้าจากฟอร์ม Mobile และตรวจแถวใน PostgreSQL |
| การเงิน | บันทึกรายจ่าย 12.34 บาทจากฟอร์ม Mobile ตรวจ decimal และ branch_id ใน PostgreSQL |
| ตั้งค่าระบบ | บันทึกระยะเวลาแจ้งเตือนวันหมดอายุ 45 วัน ตรวจค่า JSON ใน system_settings |
| สิทธิ์ | ผู้ดูแลสลับ B1 ไป B2 ได้ พนักงานขายเห็นภาพรวม ประวัติ และสินค้า มี B1 เท่านั้น ไม่มีปุ่มเพิ่มสินค้า API ตอบ 403 เมื่อเข้าถึง B2 สร้างสินค้า หรืออ่านผู้ใช้ audit การเงิน จัดซื้อ ขายส่ง ลูกค้า มูลค่าคลัง และล็อต |
| พนักงานและสิทธิ์ | รีเฟรชสิทธิ์และสาขาของ cashier (ยังไม่มี B2) ผู้ดูแลเปิดเมนูพนักงานโดยตรง ระงับบัญชีทดสอบ limited จากฟอร์ม Mobile และตรวจ users.archived_at โดยไม่ลบประวัติ |
| องค์กร | ล็อกอินผิดองค์กรได้ 401 ระบุ org_id แทรกในฟอร์มได้ 400 ค้นหา SKU เดียวกันคนละองค์กรแล้วไม่พบข้อมูลอีกองค์กร |
| npm run test:https | ผ่านบน 127.0.0.1 พอร์ต 8443 ใช้ CA ชั่วคราวตรวจ TLS ทดสอบ login, workspace, พนักงาน, สต็อก, ประวัติขาย, เพิ่มกลุ่มลูกค้า และปฏิเสธสองเส้นทาง POST ขายปลีก ทดสอบแยกจาก listener เดิม |

หมายเหตุระหว่างตรวจ: Playwright รอบแรกไม่พบ executable ในตำแหน่ง cache ที่ sandbox ตั้งไว้ จึงกำหนด `PLAYWRIGHT_BROWSERS_PATH` ไปยัง cache ที่มีอยู่ในเครื่องแล้วรันใหม่ได้สำเร็จ รอบ import ที่พบ idempotency conflict ได้แก้โค้ดและทดสอบใหม่ ส่วนกรณีชื่อปุ่มตั้งค่าในชุดทดสอบไม่ตรงกับ Web ได้แก้ locator แล้วรันใหม่ผ่าน ไม่ได้แก้ infrastructure เพื่อให้ทดสอบผ่าน

## ไฟล์

รายการแก้ไขรอบนี้ (ไม่รวมไฟล์ที่มีการแก้ไขก่อนเริ่มงาน):

- สร้าง `frontend/src/navigation.ts` เป็นแหล่งรายการโมดูลและ scope ร่วมกัน
- แก้ `frontend/src/main.tsx`, `frontend/src/forms.tsx`, `frontend/src/work.tsx` (ทางเข้าโมดูล, idempotency การนำเข้า, ระงับบัญชี)
- แก้ `mobile/App.tsx`, `mobile/api.ts`, `mobile/Management.tsx`, `mobile/build.mjs`, `mobile/matrix.mjs` (เมนู native, refresh profile, barcode fallback, bridge validation และการตรวจ coverage)
- แก้ `mobile/test/shared.cjs`, `mobile/README.md`, `docs/README.md`, `docs/MOBILE-PARITY-TH.md`, `docs/MOBILE-TABS-TH.md`
- ไม่แก้ source ของ Backend, schema, migration, seeds, infrastructure, AWS หรือข้อมูลในฐานเดิม; `mobile/management.json` และ `dist-*` เป็นไฟล์สร้างใหม่ตามปกติและถูก ignore

รายการรวมจากการพัฒนา Mobile แบบผสมก่อนรอบนี้:

- เพิ่มใน mobile ได้แก่ Management.tsx, Frame.tsx, Frame.web.tsx, build.mjs, touch.css, routes.cjs, routes.json, matrix.mjs, eslint.config.mjs และ test/https.cjs
- แก้ใน mobile ได้แก่ App.tsx, api.ts, app.json, package.json, package-lock.json, .gitignore, demo-https.cjs, test/shared.cjs และ README.md
- แก้ใน frontend/src ได้แก่ main.tsx, api.ts, dashboard.tsx, work.tsx, pos.tsx และ scanner.tsx
- เพิ่ม docs/MOBILE-PARITY-TH.md และ docs/MOBILE-TABS-TH.md พื้นที่ mobile มีอยู่ก่อนเริ่มงานและยังเป็น untracked ส่วน frontend เป็น Git submodule ต้องเก็บการเปลี่ยนแปลงทั้งสองส่วนร่วมกันเมื่อส่งรุ่น ไม่ได้ commit หรือ push

## สิ่งที่ยังไม่ยืนยัน

ยังไม่ได้ทดสอบ Expo Go และ WKWebView บน iPhone จริง รวมถึงใบรับรองและ Wi-Fi ของผู้ใช้ การให้สิทธิ์กล้อง อ่านบาร์โค้ดด้วยกล้องจริง คีย์บอร์ด การเลือกไฟล์ Excel/JSON จาก iOS Files (ทดสอบ JSON บน Expo Web แล้ว), แชร์ CSV และพิมพ์ใบเสร็จ ฉลากและ ขย.9 รวมถึงอุปกรณ์ Android การเปิดครบทุกแท็บไม่ได้ยืนยันการเขียนทุกเส้นทาง เช่น การคืน โอน ปรับสต็อก ตรวจนับ รับชำระหลายบิล ปิดกะ อนุมัติยา เปลี่ยนสิทธิ์ รีเซ็ตรหัสผ่าน หรือครบทุกรูปแบบของสิทธิ์ผสม การเปลี่ยนหน้าหรือสาขาทำให้ฟอร์มที่ยังไม่บันทึกหาย ต้องออนไลน์และตรวจประวัติเมื่อไม่ทราบผล ไม่มีข้อสรุปเรื่องการปฏิบัติตามข้อกำกับ

วิธีทดสอบบน iPhone และคำสั่งทั้งหมดอยู่ใน [คู่มือ Mobile](../mobile/README.md) ใช้ API เดิมและพอร์ต 8443 หากเปิดอยู่แล้ว ไม่ต้องรัน bootstrap หรือเริ่มฐานข้อมูลใหม่
