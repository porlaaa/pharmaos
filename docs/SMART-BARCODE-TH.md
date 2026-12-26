# PharmaOS Smart Barcode — คู่มือและผลการพัฒนา (26 ธันวาคม 2569)

## วิธีทดลองบน iPhone / Android

1. ใช้ Backend และ PostgreSQL เดิมของ PharmaOS เท่านั้น ไม่ต้องสร้างฐานข้อมูลใหม่ ไม่ต้องเชื่อม AWS
2. สำหรับ Docker local เดิม ให้ตรวจสถานะก่อน: เปิด PowerShell ใน `D:\pharmaos\infrastructure` แล้วใช้ `docker compose ps` ด้วย env เดิม หากต้องอัปเดต API image โดยคงฐานเดิม ให้ใช้ `docker compose up -d --build --no-deps api` เมื่อยืนยันว่า db/API config เดิมพร้อมใช้งาน (ไม่ใช้ down -v, init, local.sql หรือ seed กับฐานเดิม)
3. กรณีใช้ demo HTTPS proxy เดิม ให้เปิด PowerShell ที่ `D:\pharmaos\mobile` แล้วรัน `node demo-https.cjs <LAN-IP>` เฉพาะเมื่อ backend พร้อมและพอร์ต 8443 ว่าง ตรวจ IP ปัจจุบันด้วย ipconfig แทน <LAN-IP> ด้วย IPv4 ของเครื่องที่รัน proxy แล้วอัปเดต EXPO_PUBLIC_API_BASE ใน .env.local ให้ตรง (https://IP:8443/api/v1) หาก proxy เก่าเปิดอยู่ต้องใช้ proxy รุ่นใหม่เพื่อให้รู้จัก route ใหม่ ระวังว่า proxy demo ออกใบรับรองใหม่ทุกครั้งและอายุ 4 ชั่วโมง: ตรวจ fingerprint ที่ terminal และติดตั้ง/trust เฉพาะ CA ที่ตรงกันบน iPhone; ไม่ปิดการตรวจ TLS
4. เปิด PowerShell อีกหน้าต่างใน `D:\pharmaos\mobile`:

   ```powershell
   npm.cmd start -- --lan --clear
   ```

   เปิด Expo Go และสแกน QR ของ Expo โทรศัพท์และ PC อยู่ Wi-Fi เดียวกัน อนุญาต Local Network และ Camera การเปิด health/ready ผ่านเบราว์เซอร์ได้เพียงอย่างเดียวยังไม่ยืนยันว่า Expo Go เชื่อถือ CA
5. Login ด้วยบัญชีเดิม เลือกสาขา > **สแกนสินค้าอัจฉริยะ** > เปิดกล้อง > ส่องบาร์โค้ดจริง หรือกรอกเอง > ค้นหาบาร์โค้ด
6. เมื่อพบสินค้า ตรวจชื่อ หน่วยและตัวคูณ ราคา (ตามสิทธิ์) คลัง LOT วันหมดอายุและคงเหลือของสาขาที่เลือก ไม่แก้สต็อกอัตโนมัติ หากเปิดสแกนต่อเนื่อง กล้องจะรับรหัสต่างกันและเว้นการยิงซ้ำ หากไม่พบ จะหยุดกล้องเพื่อให้ตรวจสอบ
7. หากไม่พบและมี catalog ให้กดลงทะเบียน กรอก SKU (ค่าเริ่มต้นคือบาร์โค้ด) ชื่อ หน่วยฐาน หมวดหมู่ และรายละเอียดฉลาก ถ่ายหน้า/หลัง/ด้านข้างได้อย่างละหนึ่งรูป ตรวจข้อมูลจริงแล้วเปิดสวิตช์ยืนยันก่อนบันทึก เมื่อสำเร็จ ค้นหาจากเว็บในสินค้าทันที
8. AI เป็นทางเลือก: กดส่งรูปฉลากไป AI ด้วยความตั้งใจหลังตั้งค่าฝั่ง backend แล้ว ผลคำแนะนำไม่ถูกบันทึกเอง ตรวจจากฉลากก่อนเลือกนำเฉพาะชื่อ/รายละเอียดมาแก้ไข ไม่ใช้ AI เลือกประเภท/ชั้นยา ราคา วันหมดอายุ หรือ LOT เข้า master โดยอัตโนมัติ
9. รับสินค้า/นับ/โอน: ใช้เมนูจัดซื้อหรือคลังเดิม สแกนในใบสั่งซื้อ/รับสินค้า/ตัวเลือกสินค้าและ LOT หรือสแกนยอดคงเหลือแล้วเลือก LOT จริงก่อนนับ ต้องตรวจหน่วย ตัวคูณ จำนวน และวันหมดอายุ ไม่สร้างธุรกรรมจากการสแกนเฉย ๆ
10. เว็บรองรับเครื่องสแกน USB โหมด keyboard wedge: เปิดหน้าต่างสแกน คลิกช่องรหัส ยิงบาร์โค้ด และส่ง Enter (หรือตั้ง scanner suffix เป็น Enter) ไม่ต้องเปิด POS บนมือถือ

## ตัวอย่างข้อมูลทดสอบ (ไม่ seed ฐานผู้ใช้)

| ข้อมูล | ค่า |
|---|---|
| ชื่อ | Mivolis Narbenpflege |
| บาร์โค้ด EAN-13 | 4066447835229 (เลขตรวจสอบถูกต้อง) |
| แบรนด์ | Mivolis |
| ปริมาณ | 30 ml |
| ประเทศผลิต | Germany |
| LOT บนกล่องตัวอย่าง | 00910726 (เก็บเลขศูนย์) |
| วันหมดอายุ | ไม่ทราบ; 12M เป็นระยะหลังเปิดใช้ ไม่ใช่วันหมดอายุ |
| หน่วยฐาน | ให้ผู้ใช้เลือกตามภาชนะจริง เช่น tube |
| ราคา / จำนวนคงเหลือ | ไม่ได้ให้มา ห้ามสมมติ |

ไม่บันทึก LOT ใน product master และไม่รับสินค้าจริงด้วยวันหมดอายุสมมติ: แบบฟอร์มรับสินค้าปัจจุบันของ Backend ต้องการวันหมดอายุ ให้ตรวจฉลาก/นโยบายก่อนบันทึก stock; ไม่ปรับกฎสต็อกเพื่อข้ามเงื่อนไข

## Feature matrix

| ฟังก์ชัน | สถานะ |
|---|---|
| กล้อง Expo Camera iOS/Android, EAN-13, EAN-8, UPC-A/E, Code128/39, QR, Data Matrix | กำหนดรูปแบบไว้; export ทั้งสอง OS; ยังไม่ทดลองกล้องจริง |
| ไฟฉาย, สั่น, manual, กัน event ซ้ำและสแกนต่อเนื่อง | ทำแล้ว; มี unit test event gate และ flow manual |
| ค้นหา, รูป, รายละเอียด, ราคาตามสิทธิ์, LOT/expiry สาขาที่เลือก | API จริง, ทดสอบ DB และ RLS |
| สินค้าไม่พบ -> ลงทะเบียน, ตรวจ duplicate, รูปหน้า/หลัง/ข้าง | ทำแล้ว; register atomic + unique + audit; grant รูปสำหรับฐานเดิมยังไม่ได้ apply |
| AI อ่านฉลาก | API optional; disabled เมื่อไม่มี config; ทดสอบ mock ไม่ได้เรียก provider จริง |
| หน่วยบรรจุและหลายบาร์โค้ด | ใช้ตาราง/เมนูเดิม, ทดสอบหน่วยที่สอง factor 6 และรหัสมีเลข 0 นำหน้า |
| จัดซื้อ/รับสินค้า | ตัวสแกนหน่วย/บรรทัดรับสินค้าที่มีอยู่ |
| คลัง/นับสต็อก | ตัวสแกนยอดคงเหลือกรองสินค้า เลือก LOT แล้วนับ/อนุมัติด้วย workflow เดิม |
| โอนคลัง/LOT | เพิ่มตัวกรองสินค้าด้วย barcode ในตัวเลือก LOT; ไม่เลือก LOT อัตโนมัติ |
| ขายส่ง | ใช้ workflow สแกนเดิม; ไม่เพิ่ม POS ขายหน้าร้าน |
| Web/USB | ช่องสแกนรองรับ keyboard wedge/Enter; เพิ่มแสดงรายละเอียดและรูปจากฐานเดียวกัน; กล้องเว็บใช้ multi-format decoder |
| ประวัติการสแกน | 25 รายการล่าสุดในรอบหน้าจอ; บันทึก audit การลงทะเบียน ไม่เก็บทุก lookup ถาวร |

## API และสิทธิ์

- GET /api/v1/products/scan?barcode=4066447835229&type=ean13 — read + assigned branch; found false เมื่อไม่พบ ไม่ปะปนสินค้าอีกองค์กร; ราคาเฉพาะ catalog/pos; stock RLS สาขาที่เลือก, จำกัด 200 แถวและแจ้งเมื่อเกิน
- POST /api/v1/products/scan-register — catalog; medicine=true ต้องมี pharmacy ด้วย; X-Branch-Id, Bearer, Idempotency-Key; รับ fields ของ products + type, metadata, photos[{side,jpeg}]; product, base unit, barcode, attributes, photos และ audit อยู่ใน transaction เดียวกัน; unique org+barcode/SKU ป้องกันการเขียนซ้ำ
- POST /api/v1/products/recognize — catalog, same headers; รับรูป JPEG 1–3 รูป; คืน suggestions + requires_review (ไม่แก้ product/stock), 503 เมื่อไม่มี config; ใช้ OpenAI Responses API ด้วย OPENAI_API_KEY และ PHARMA_VISION_MODEL ที่ตั้งไว้เฉพาะ backend (model ต้องรองรับภาพและ structured output); จำกัดเวลา 12 วินาที, store:false, ประเมินค่าบริการและการส่งข้อมูลภายนอกก่อนเปิดใช้
- GET /api/v1/products/detail — เพิ่ม attributes และ images แบบ additive; ใช้บน Web/embedded Mobile; API เดิม products/barcode, products, categories, units, barcodes และ inventory/balances, inventory/count, purchases/receive, transfers/wholesale คงเดิม
- WebView / HTTPS proxy allowlist เพิ่มเฉพาะ 3 route ใหม่; ยังป้องกัน retail writes ตามเดิม
- ฐานเดิมมี product_barcodes UNIQUE(org_id,barcode), product_units.factor, product_attributes, product_images, inventory_batches, inventory_balances; ไม่ต้องเพิ่ม table หรือแก้ schema/RLS

## แผนอัปเดตสิทธิ์ฐาน local เดิม (ยังไม่รัน)

พบว่า pharma_api มี SELECT แต่ไม่มี INSERT รูปภาพใน local bootstrap เดิม จึงเพิ่ม column INSERT เฉพาะ org_id,product_id,uri ใน backend/local.sql สำหรับฐานทดสอบใหม่ และเตรียม `backend/deploy/local-product-images-grant.sql` สำหรับฐาน local เดิม (ไม่มี UPDATE/DELETE, ไม่แตะตาราง แถว หรือ RLS)
- SHA256: 545EF97BA2E767C8ED91C170C9BE406910C8515FC6B9FAE1E3ED7E72F3457F13
- ก่อน apply: ตรวจ target คือ local pharmaos_dev เท่านั้น, ยืนยัน owner role และ RLS, บันทึก grants เดิม, backup และ restore rehearsal, ตรวจ checksum และขออนุมัติ exact script จากเจ้าของระบบ; ไม่ใช้ AWS/RDS/shared
- Script transaction เดียว lock_timeout 4s / statement_timeout 12s; ตรวจ role ไม่เป็น superuser/BYPASSRLS/owner และ RLS enabled แล้วตรวจ grant ใหม่ ถ้าผิดพลาด transaction rollback
- หลัง apply: ทดสอบ upload รูปใน test tenant, ตรวจ audit/RLS, ตรวจ web/mobile อ่านรูปได้ และสิทธิ์ UPDATE/DELETE ไม่เพิ่ม
- Recovery: ถ้า grant ใหม่ทำให้เกิดปัญหา และตรวจแล้วว่า 3 column ไม่มีสิทธิ์ INSERT มาก่อน ให้ owner ถอนเฉพาะ grant นี้ด้วย `REVOKE INSERT(org_id,product_id,uri) ON pharma.product_images FROM pharma_api;` หลังอนุมัติ; ไม่ลบรูปหรือข้อมูลที่มีอยู่
- ห้าม rerun backend/local.sql หรือ demo setup กับ DB เดิมเพื่อแก้ปัญหานี้
- หากยังไม่ apply สมาชิก catalog ยังลงทะเบียนแบบไม่ถ่ายรูปได้; เมื่อมีรูป API จะคืน 503 image_upload_not_ready ก่อนสร้างสินค้า และ rollback จนกว่าสิทธิ์ตรงกัน

## ข้อจำกัด

- ไม่ได้ทดสอบกล้อง ไฟฉาย สั่น หรือ USB hardware บนอุปกรณ์จริง ยังต้อง acceptance test บน iPhone/Android/USB; export ไม่ใช่การติดตั้ง native app
- JPEG ขนาด base64 ไม่เกิน 25,000 ตัวอักษรต่อภาพ สูงสุด 3 รูปต่อคำขอลงทะเบียน เพื่อคง body limit/API เดิมและลดขนาดข้อมูล; ภาพละเอียดอาจอ่านตัวอักษรเล็กไม่ชัด ยังไม่ได้ใช้ object storage หรือ upload แบบ multipart; 12 รูปล่าสุดต่อสินค้าในการแสดงผล
- QR/Data Matrix ใช้ข้อความตรงกับบาร์โค้ดที่ลงทะเบียน ไม่แยก GS1 Application Identifiers/LOT/expiry อัตโนมัติ; control characters ไม่รับ; รหัส UPC-A กับ EAN-13 ที่นำหน้าศูนย์ต้องลงทะเบียน alias หน่วยเดียวกันอย่างชัดเจน (ไม่มีการรวมรหัสโดยอัตโนมัติ)
- การกรอกตัวเลข 8/12/13 หลักใน Smart Scanner จะตรวจ checksum แบบ GTIN; SKU แบบตัวเลขที่ไม่ใช่ GTIN ต้องใช้การค้น SKU เดิมหรือสแกนด้วยประเภท Code128
- การนับและโอนยังต้องเลือก LOT เองจากรายการที่ Backend ให้ ไม่ยืนยัน LOT ด้วยบาร์โค้ดสินค้าทั่วไป; ไม่รวมจำนวนด้วย scanner อัตโนมัติ
- AI ไม่รับประกัน OCR ถูกต้อง ทุก field ที่อ่านไม่ได้ควรเป็น null ต้องตรวจจากฉลากจริง และไม่ใช้ผลเพื่อจัดชั้นยาอัตโนมัติ
- ไม่มีการแก้ไขฐานข้อมูลผู้ใช้หรือ AWS ในรอบนี้; ไม่อนุมัติ production จาก local test

## ไฟล์ที่เกี่ยวข้อง

- Backend: src/barcode.ts, src/catalog.ts, src/vision.ts, .env.example, local.sql, deploy/local-product-images-grant.sql, test/api.test.js, openapi.json, pharmaos.postman_collection.json, docs/api-reference.md
- Mobile: SmartScanner.tsx, scanGate.ts, App.tsx, Management.tsx, api.ts, routes.json, package.json, test/scanner.cjs, test/shared.cjs, test/https.cjs
- Web: src/forms.tsx, src/scanner.tsx, src/work.tsx
- Docs: docs/SMART-BARCODE-TH.md, docs/BACKEND_FINAL_REPORT.md

## ผลทดสอบรอบ Smart Barcode

| งานตรวจ | ผล |
|---|---|
| Backend lint, typecheck, build, spec | ผ่าน |
| Backend Jest/Supertest บน PostgreSQL แยกชั่วคราว | 30/30 ผ่าน; รวม checksum, Mivolis unknown/register/replay/duplicate, alternate unit, leading zeros, images, invalid image, permission/RLS, AI disabled/mock และ rehearsal สคริปต์ grant |
| Web lint, typecheck, build, Vitest | ผ่าน 6/6 |
| Playwright Web E2E | ผ่าน 1/1 (workflow ร้านยา) |
| Expo Mobile lint, typecheck | ผ่าน |
| Expo export iOS และ Android | ผ่าน (bundle Hermes; ไม่ใช่การติดตั้งหรือทดสอบกล้องอุปกรณ์จริง) |
| Mobile scan gate | ผ่าน (ยิงรหัสเดิม/สลับเร็วซ้ำ, reset) |
| Mobile shared browser automation | ผ่าน; Smart scanner manual unknown -> ลงทะเบียน -> Web เห็นข้อมูลเดียวกัน; 11 modules / 85 tabs; ตรวจ retail rejection, ซื้อ/รับสินค้า, wholesale, สิทธิ์และสาขา |
| Mobile HTTPS loopback 8443 | ผ่าน; CA จริงที่ test proxy สร้าง, GET scan/POST register, recognition validation, retail denied; ไม่ใช่ iPhone network test |
| Database npm test | ผ่านบนสำเนาแยก Windows PostgreSQL 17.12 รวม 106 ตาราง 6 views 276 FK 446 indexes การจองและปรับสต็อกพร้อมกัน และ ERD 10 ไฟล์ ไม่มีการแก้ model หรือสร้าง schema ใหม่ด้วย Python |
| AI provider จริง / กล้อง iPhone, Android / USB scanner physical | ยังไม่ได้ทดสอบ |
| การเปลี่ยนสิทธิ์ database เดิม | ยังไม่รัน; ต้องอนุมัติและ backup/restore rehearsal ฐานเป้าหมายก่อน |

คำเตือน build ที่พบ: Rollup ลบ annotation PURE จาก Zod dependency และ Metro แจ้ง NO_COLOR; build สำเร็จ ไม่ได้แก้ dependencies เพื่อปิด warning
