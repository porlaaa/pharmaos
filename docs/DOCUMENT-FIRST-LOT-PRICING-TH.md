# PharmaOS · รับสินค้าจากเอกสาร / ชั้น LOT และราคา (27 ธันวาคม 2569)

## ขั้นตอนใช้งานบน Web และ Mobile

1. จัดซื้อ → เพิ่มใบสั่งซื้อ → เลือกผู้จำหน่ายและคลัง (เพิ่มผู้จำหน่ายในฟอร์มเดิมได้)
2. ระบุเลขที่และวันที่ใบส่งสินค้าจริง หรือเปิด "เริ่มจากใบส่งสินค้า / Excel" เพื่อคัดลอก 3 คอลัมน์ (barcode, quantity, unit_price) หรือเลือกไฟล์ .xlsx ที่มีหัวคอลัมน์ดังกล่าวและ description (ไม่บังคับ) บาร์โค้ดต้องเป็นข้อความ ไม่ตัดเลขศูนย์ด้านหน้า จำกัด 100 รายการ / 500 KB ต่อไฟล์
3. ตรวจแต่ละรายการกับเอกสารและสินค้าจริง หากไม่พบรหัส เลือกสินค้าและหน่วยเดิม, หน่วยบรรจุใหม่, หรือสินค้าใหม่ ไม่จับคู่ด้วยชื่อยาอย่างเดียว ตรวจต้นทุนต่อหน่วยซื้อ ไม่ใช่ราคาขาย แล้วสร้างฉบับร่าง
4. ผู้มีสิทธิ์ approve อนุมัติใบสั่งซื้อ จากรายละเอียดเลือก "รับสินค้ายกลัง / ลังรวมตามใบส่งสินค้า" สแกน 1 ครั้งต่อสินค้า/หน่วยบรรจุและ LOT แล้วกรอกจำนวนจริง เช่น 100 ขวด ใช้หนึ่งบรรทัด ถ้าต่าง LOT แยกบรรทัด
5. หากต้องการราคาใหม่สำหรับสต็อกที่จะรับ เลือกหน่วยแล้วกด "ตั้งราคาขายสำหรับสต็อกที่จะรับ" เลือก Retail/Wholesale ให้ตรงหน่วย ราคาแรกใช้กับสต็อกที่ยังไม่มีราคา การเปลี่ยนราคาจากราคาที่ใช้อยู่ต้องมีทั้ง catalog และ approve
6. ตรวจจำนวน/LOT/หมดอายุและเอกสาร แล้วจึงยืนยันรับเข้าทั้งชุดใน transaction เดียว
7. POS ใช้ราคาของชั้นสต็อกที่จัดสรรจริง ไม่ใช่ราคาล่าสุดอย่างเดียว บิลสามารถแบ่งสินค้าเดียวกันเป็นหลายบรรทัดตามราคา เช่น 3 × 10 + 1 × 12 = 42 บาท การคืนเงินอิงบิลเดิม ไม่ใช้ราคาปัจจุบัน

Web และ Mobile management ใช้ฟอร์มร่วมกัน; native SmartScanner เพิ่มทางเลือกเชื่อมบาร์โค้ดกับสินค้า/หน่วยเดิมหรือเพิ่มหน่วยใหม่ด้วย API เดียวกัน ไม่เพิ่ม POS ขายปลีกใน Mobile.

## หลักข้อมูล

- SKU ระบุสินค้า; barcode ระบุหน่วยบรรจุ ไม่ใช่ serial number รายขวดหรือเลข LOT
- หลาย barcode ต่อหน่วย (alias) ได้; barcode หนึ่งรหัสในองค์กรแมปหน่วยเดียว รหัสเก่าคงอยู่ ไม่เขียนทับรหัสของสินค้าอื่น
- inventory_batches แสดงชั้นการรับเข้าภายใต้ LOT จริงเดียวกันได้ แต่ละ batch ID มีต้นทุนและประวัติของตนเอง วันหมดอายุของ LOT เดียวกันต้องตรงกัน และเรียกคืนทุกชั้นของ LOT เดียวกัน
- batch_unit_prices: ราคา ณ เวลารับหรือราคาแรกที่ตั้งในแต่ละหน่วยและชุดราคา, append-only, FK แบบ org-scoped และ RLS แยกองค์กร
- sale_quote_allocations: แผนจัดสรรที่ Backend สร้าง ณ เวลาคิดราคา ผูกชั้นสต็อกกับ sale_item, ไม่ใช่การจองจริง; ledger เดิมยังเป็นแหล่งข้อมูลสต็อกและบังคับตรวจล็อตหมดอายุ/เรียกคืน/จำนวนตอนตัดจริง
- FEFO (หมดอายุก่อนขายก่อน) มาก่อนลำดับเวลารับเข้า ถ้าวันหมดอายุเท่ากันรับเข้าก่อนขายก่อน จึงอาจขายราคาใหม่ก่อนหากล็อตใหม่หมดอายุก่อน ต้องแยกหรือจัดวางชั้นสต็อกจริงตามที่แสดงในตะกร้า
- ถ้าหน่วยขายใหญ่ไม่สามารถแบ่งจำนวนระหว่างราคาได้อย่างแม่นยำระดับ 6 ทศนิยม ให้เลือกหน่วยเล็ก ไม่อนุมานราคาขายแทน
- บิลพักใหม่รักษาแผนราคาและชั้นสต็อกที่คิดราคา หากของหมด/ถูกเรียกคืนก่อนชำระ ระบบปฏิเสธ ไม่เปลี่ยนราคาเงียบ ๆ
- เอกสารต้นทางเป็นการอ้างอิงใน audit_logs ไม่ใช่แบบบัญชี อย. และไม่ใช่หลักฐานรับรองข้อกฎหมาย ตรวจเลขซ้ำในใบสั่งซื้อที่ผู้ใช้เข้าถึงได้ (แยกตามผู้จำหน่าย); การตรวจรับบางส่วนใช้เลขเอกสารเดียวกันได้
- OCR อ่าน JPEG ไม่เกิน 63 KB เมื่อมีการกำหนดค่า AI และผู้ใช้ยินยอมส่งภาพ ข้อมูลที่อ่านได้เป็นเพียงฉบับร่าง ผู้ใช้ต้องกรอกต้นทุนและตรวจหน่วยเอง ยังไม่รองรับ PDF โดยตรงหรือ OCR เอกสารทุกแบบ

## API ที่เกี่ยวข้อง

- POST products/link-barcode: barcode, product_id, unit_id หรือ unit + factor (เลือกอย่างใดอย่างหนึ่ง); catalog, Idempotency-Key, X-Branch-Id
- POST purchases: เพิ่ม document_number/document_date (ระบุคู่กันเมื่อใช้); purchase
- POST purchases/recognize-document: purchase_id ไม่บังคับเมื่อต้องการอ่านก่อนสร้างใบสั่งซื้อ
- POST purchases/receive-batch: ใช้ของเดิม; รองรับหลาย receipt layers ของ LOT เดียวกัน
- POST prices: เก็บ snapshot ราคาเดิมก่อนใช้ default ใหม่; catalog และ approve เมื่อเปลี่ยนราคาที่มีผลอยู่แล้ว
- POST pos/validate: คืนรายการตามราคาและ LOT ที่จัดสรร, ไม่รับราคา/LOT จาก client
- POST pos/sales, pos/checkout: คำนวณราคาและตัด ledger จากแผนจริง
- GET pos/catalog: ราคาแสดงของชั้นแรกที่พร้อมขาย; ยอดจริงใช้ quote เมื่อเลือกจำนวน

OpenAPI, Postman และ backend/docs/api-reference.md สร้างจาก route จริง

## ERD ส่วนเพิ่ม

อ้างอิง database/docs/erd/05-inventory.mmd และ 06-sales.mmd ที่สร้างจาก local schema:

- organizations → products → product_units → product_barcodes (หลายรหัส)
- products → inventory_batches (หลาย receipt layers ต่อ LOT)
- inventory_batches + product_units + price_lists → batch_unit_prices (ราคา immutable)
- sale_items → sale_quote_allocations → inventory_batches (แผน)
- sale_items → sale_item_batch_allocations → inventory_movements (ตัดจริง/ตรวจสอบย้อนหลัง)

## แผนย้ายฐานข้อมูลเดิม

ไฟล์ database/migrations/lot-pricing-candidate.sql เป็น **candidate เท่านั้น** ห้ามใช้ schema.sql ซึ่งเป็น empty target สำหรับอัปเกรดฐานเดิม ห้ามรัน local.sql หรือ demo/clean seed กับฐานเดิม

SHA-256: 58FE83EBFB7841A4369619EC81602C080BF0A514023166F7FF569C42C4EBF954

1. ตรวจ catalog ของฐานเป้าหมายจริง: PostgreSQL version, ตาราง, คอลัมน์, constraint เดิม, grant/RLS, role ownership, ขนาดข้อมูลและบิลพัก ตรวจฐาน/host ให้ชัดเจน
2. สำรองพร้อมทดสอบ restore แยก ก่อนอนุมัติ checksum ที่ตรงกับ candidate และแผน downtime; หยุดรับ/ขายระหว่าง upgrade
3. Candidate ทำใน transaction, lock_timeout 4 วินาที, statement_timeout 60 วินาที; สร้าง 2 ตาราง, FK/index/RLS/immutable trigger, เปลี่ยน unique constraint เฉพาะ LOT เพื่อรองรับ receipt layer (ไม่ลบตาราง/แถว), ปรับ guard/recall/FEFO, backfill ราคาที่มีผล ณ เวลา migration เท่านั้น
4. Backfill ไม่อ้างว่าเป็นราคาขายประวัติศาสตร์ที่ไม่เคยถูกเก็บ: ต้องให้เจ้าของตรวจว่าราคาปัจจุบันเป็นราคาเก่าที่ต้องการรักษา; เก็บ invoice เดิมครบ บิลพักที่มีมาก่อน migration ยังใช้กลไกเดิม ควรตรวจและสะสางภายใต้สิทธิ์ก่อนเปลี่ยนระบบ
5. ซ้อมกับสำเนาทดสอบก่อนจริง ตรวจ counts/ยอด stock ledger, ยอดขาย, ต้นทุน, RLS, barcode, FEFO, ราคาสองชั้นและ rollback; หาก lock/validation ไม่ผ่านให้ rollback ก่อน commit
6. หลัง commit ห้ามย้อน unique constraint หากมี receipt layers ใหม่ เพราะอาจทำให้ข้อมูลสูญหาย ใช้ forward fix หรือ restore ที่ผ่านการตรวจรับโดยเจ้าของและแผน reconcile
7. เปิด backend/frontend/mobile รุ่นเดียวกันเมื่อฐานพร้อมแล้ว; ยังไม่ได้ migrate ฐานที่ใช้งานจริง ไม่รีสตาร์ตบริการของผู้ใช้ และไม่แก้ AWS

ซ้อม incremental migration กับ schema รุ่นก่อนที่ pin cc991462fb551c2283615ec6014b034f666e6c78 บน PostgreSQL 17.12 ส่วนตัว: ผ่าน rollback, backfill, ตรวจ fingerprint จำนวน batch/movement/ยอด on_hand/sale count/sale total/received คงเดิม และ RLS/grant. ไม่ใช่การ restore ฐานข้อมูลของผู้ใช้จริง.

## ขอบเขตและงานต่อ

- ไม่ได้ตัดสินว่า schema นี้ผ่านข้อกำหนด ข.ย.9–13 หรือใบอนุญาต ไม่ได้แก้กฎ compliance
- ยังไม่ได้ปรับ multi-company ledger และทะเบียนใบอนุญาตแยกนิติบุคคลเพิ่มเติมในรอบนี้; ใช้ tenant และ branch เดิม
- การเลิกใช้งาน alias ที่บันทึกผิดต้องมี workflow อนุมัติ/ประวัติเพิ่มเติม ปัจจุบันเพิ่มรหัสใหม่โดยคงรหัสเก่า
- ไม่มีไฟล์เอกสาร supplier ตัวจริงในชุดทดสอบ; ต้องทดลองกับไฟล์จริงและการจัดวางยาในโกดัง
- ยังไม่ยืนยัน AI live หรือ PDF/OCR ทุกชนิด; ไม่ได้ส่งข้อมูลเอกสารจริงออกภายนอก

## ทดลองแยกจากเซสชันปัจจุบัน (Web เท่านั้น)

ถ้ามี PharmaOS เดิมรันที่ 5173 อยู่ และต้องการทดสอบฟีเจอร์ใหม่โดยไม่ปิดหรือล้างข้อมูลเดิม ให้เปิด PowerShell อีกหน้าต่างแล้วรัน:

```powershell
Set-Location D:\pharmaos
$env:PHARMA_TEST = '1'
$secret = Read-Host 'รหัสผ่าน admin ของฐานทดสอบใหม่ (อย่างน้อย 12 ตัวอักษร)' -AsSecureString
$env:DEMO_PASSWORD = [System.Net.NetworkCredential]::new('', $secret).Password
try {
  node dev.cjs --clean
} finally {
  Remove-Item Env:PHARMA_TEST,Env:DEMO_PASSWORD -ErrorAction SilentlyContinue
}
```

เปิด http://127.0.0.1:35173, ใช้ชื่อ admin กับรหัสที่เพิ่งตั้ง (ไม่ใช่บัญชีเดิม), API 33001. พอร์ตทั้งสองต้องว่าง โหมดนี้สร้างฐานทดสอบชั่วคราวใหม่เท่านั้น ไม่กระทบ 5173/3000 ไม่เชื่อม AWS และไม่ควรนำเข้าข้อมูลจริงที่ต้องเก็บถาวร. ถ้าต้องการใช้ข้อมูลเดิม ต้องตรวจและอนุมัติ migration ตามหัวข้อข้างต้น.

## ผลทดสอบจริงรอบนี้

| ส่วน | ผล |
|---|---|
| Backend | lint, typecheck, build, Jest 35/35, spec ผ่าน |
| Database | npm test ผ่าน: schema และ local rehearsal, incremental migration/rollback จาก schema เดิม, ledger, concurrency, RLS, role checks, ERD 10/10 |
| Web | lint, TypeScript ผ่านใน build, Vite build ผ่าน, Vitest 10/10 |
| Browser E2E | flow.spec.ts ผ่าน (ขาย/รับ/คืน/โอน/ขายส่ง); clean.spec.ts ผ่านรอบสุดท้าย รวมเปิดฐานว่าง, เพิ่มสินค้ารายแรก, บาร์โค้ดใหม่และ alias, คงข้อมูลร่าง, ราคาหน่วยขาย, TSV และไฟล์ XLSX fixture จริง 100 หน่วย, บังคับตรวจทานก่อนบันทึก |
| Expo | Web export + test/shared.cjs ผ่าน (11 modules, 89 tabs, native barcode alias, PO, batch receipt, finance, permission, branch/tenant denial, no retail POS); scanner gate, trusted HTTPS loopback ผ่าน |
| ข้อสังเกต | Vite เตือน @__PURE__ annotation ของ dependency Zod ระหว่าง bundle แต่ build สำเร็จ; รอบแรกของ E2E ใช้ locator เก่าหลังเพิ่มตัวเลือก barcode และ label จำนวนซ้ำ แก้แล้ว rerun ผ่าน |

ไม่ได้ยืนยันกล้องจริงบน iPhone ในรอบนี้; งานทดสอบใช้ isolated embedded PostgreSQL 17.12 ไม่ใช้ข้อมูลจริง.

Mobile iOS export รอบสุดท้ายหลังปรับ label ราคาและฟอร์ม Web: lint/typecheck/build ผ่าน (654 modules); ไม่ใช่การทดสอบบนอุปกรณ์จริง.
