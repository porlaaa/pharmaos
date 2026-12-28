# PharmaOS — Multi-Company Central Distribution

วันที่ 26 ธันวาคม 2569 — รุ่นพัฒนาทดสอบในเครื่อง **ไม่ใช่รุ่นเปิดใช้จริง**

## ขอบเขตที่เจ้าของยืนยัน

- ศูนย์กลางจัดซื้อจาก Supplier และขายส่งไปยังร้านในเครือ 3–4 ร้าน ตลอดจนลูกค้าภายนอก
- ร้านในเครือเป็นคนละนิติบุคคล ใบอนุญาตแยก บัญชีและสต็อกแยก ใช้ Web/Mobile ร่วมกัน; ร้านภายนอกเป็น customer ไม่ใช่ผู้ใช้
- หนึ่ง organization ต่อหนึ่งนิติบุคคล; branch คือสถานที่หนึ่งในนิติบุคคลนั้น ไม่ใช่ตัวแทนบริษัทอื่น
- การซื้อขายระหว่างบริษัทเป็น PO/SO ไม่ใช่ stock transfer ภายใน organization เดียว
- Mobile ไม่เพิ่ม POS ขายหน้าร้าน; ใช้ API เดิมและ native scanner ผ่าน management bridge เดิม

## Actual gap analysis ของ source ใน D:\pharmaos

| เรื่อง | ของเดิม | รุ่นนี้ / งานต่อ |
|---|---|---|
| แยกบริษัท | organizations, org-scoped FK, RLS, login ตาม org, RBAC/branch | เพิ่มข้อมูลนิติบุคคลต่อ org และทดสอบด้วยสอง org จริงใน DB จำลอง; ยังไม่มี Business Group membership/สลับบัญชีข้าม org โดยไม่ login |
| ใบอนุญาต | license_ref ของพนักงาน | เพิ่มบันทึกประวัติใบอนุญาตสาขาและลูกค้าผ่าน audit แบบ append-only; ยังไม่ใช่ทะเบียนรับรอง/ตรวจหมดอายุอัตโนมัติ |
| สินค้ากลาง | products, units, barcodes อยู่ภายใน org, scanner เดิม | คงการแยก org; ยังไม่มี catalog mapping ระหว่าง org |
| รับสินค้า | PO, อนุมัติ, partial receipt 1 บรรทัด, LOT, ledger | เพิ่ม atomic batch 1–100 บรรทัด หน่วยบรรจุ, หลาย LOT, ใบส่งสินค้า, import แบบ TSV และ OCR ฉบับร่าง |
| เอกสาร Supplier | supplier products, PO, AP, VAT fields | เพิ่มเลข/วันที่เอกสารที่ตรวจรับจริงและหน้าดู/พิมพ์รายการ; ไม่เก็บไฟล์ต้นฉบับ ไม่ใช่ใบกำกับภาษีราชการ |
| Intercompany | transfers ภายใน org เท่านั้น | ยังไม่เพิ่ม linked PO/SO และการส่งข้อมูลข้าม org; ต้องมีคู่ค้าที่จับคู่ทั้งสองฝ่าย |
| External wholesale | customers, wholesale_orders, sales, invoices, credit, deliveries | มีอยู่แล้ว; เพิ่มประวัติใบอนุญาตลูกค้า ไม่กำหนดให้ลูกค้ามี user |
| Picking & packing | picking view, deliveries ต่อ sale item | มีขั้นบันทึกส่งสินค้า; ยังไม่มี pack/dispatch manifest ต่อ LOT แบบใหม่ |
| QR receiving | scanner อ่านรหัสได้; QR payment แยก | ยังไม่มี delivery QR ที่ผูกผู้รับและเอกสารต้นทาง; ไม่ใช้ QR payment มาปะปน |
| Accounting | AP, AR, invoices, credit, financial reports แยก org | ไม่ใช่ GL ครบวงจร/งบการเงิน/ปิดรอบ; ยังไม่มี intercompany reconciliation และ consolidated dashboard |
| ข.ย. | มีรายงานร่าง 9,10,11,13 ตามการกำหนด flag เดิม | ยังไม่รับรอง; ข.ย.12 และเงื่อนไขฉบับปัจจุบันต้องทำหลังตรวจเอกสารจริง |

## Workflow ที่ใช้ได้ในรุ่นนี้

1. Login เข้า organization ของตน เลือก branch ที่มีสิทธิ์ purchase
2. จัดซื้อ > ใบสั่งซื้อ > เลือก PO ที่อนุมัติแล้ว > รายละเอียด > รับสินค้ายกลัง / ลังรวมตามใบส่งสินค้า
3. ระบุเลขที่และวันที่เอกสารจาก Supplier
4. สแกนบาร์โค้ดหนึ่งครั้งต่อสินค้า/หน่วย/LOT หรือเลือกสินค้าและหน่วยที่ลงทะเบียนไว้ ระบุจำนวนหน่วยบรรจุ (ไม่ใช่จำนวนหน่วยฐาน) และ LOT/expiry ที่ตรวจจริง
5. หากมีข้อมูล Excel คัดลอก TSV 4 คอลัมน์ไม่มีหัวตาราง: barcode, quantity, lot, expiry YYYY-MM-DD. บาร์โค้ดต้องจับคู่ได้หนึ่งบรรทัด PO; หากไม่ชัดเจน ระบบไม่ import ให้เดา
6. OCR เป็นทางเลือก: JPEG ไม่เกิน 63 KB (ครอปให้อ่านได้), ใช้ provider AI ที่ตั้งค่าไว้ด้วย OPENAI_API_KEY และ PHARMA_VISION_MODEL; การกดส่งจะส่งภาพออกไปที่ provider หากต้องการใช้ข้อมูลจริงต้องได้รับอนุญาตตามนโยบายข้อมูลก่อน ผลที่ได้เป็นข้อความร่าง ไม่ auto-post และต้องตรวจต้นฉบับ
7. ตรวจจำนวนจริงและใบส่งสินค้า เลือก checkbox ยืนยัน แล้วกดรับทั้งชุด
8. จัดซื้อ > เอกสารตรวจรับสินค้า > ดูรายละเอียด LOT/จำนวนฐาน/ต้นทุนและพิมพ์รายการภายใน

การรับแบบเดิมยังใช้ได้และรับ quantity เป็นหน่วยฐานเหมือนเดิม. แบบใหม่แปลงด้วย factor ในฐานข้อมูล ตรวจ barcode ตรง unit_id, product ตรง PO, ไม่เกินค้างรับรวม, ไม่รับล็อตหมดอายุ/เรียกคืน, ใช้ราคาจาก PO. Lock PO ก่อนประมวลผลทุกบรรทัด; ถ้าบรรทัดใดผิดทั้งหัวเอกสาร รายการ และ ledger rollback. Retry ด้วย key เดิมคืนผลเดิม. เลขใบส่งสินค้าอาจซ้ำได้เมื่อทยอยรับ; ไม่ใช่ตัวแทน idempotency key. การรับซ้ำโดยคนสร้าง draft ใหม่และยังไม่เกิน PO ต้องตรวจสอบจากเอกสารจริง (ยังไม่มี duplicate-document policy ระดับธุรกิจ).

## ERD — ข้อมูลที่มีจริง (ย่อ)

```mermaid
erDiagram
  organizations ||--o{ branches : org
  organizations ||--o{ system_settings : org
  organizations ||--o{ audit_logs : org
  organizations ||--o{ products : org
  organizations ||--o{ customers : org
  branches ||--o{ warehouses : branch
  products ||--o{ product_units : packaging
  product_units ||--o{ product_barcodes : barcode
  suppliers ||--o{ purchase_orders : vendor
  warehouses ||--o{ purchase_orders : destination
  purchase_orders ||--o{ purchase_order_items : ordered
  purchase_orders ||--o{ goods_receipts : received
  goods_receipts ||--o{ goods_receipt_items : items
  purchase_order_items ||--o{ goods_receipt_items : line
  inventory_batches ||--o{ goods_receipt_items : lot
  goods_receipt_items ||--o{ inventory_movements : ledger
  customers ||--o{ wholesale_orders : buyer
  wholesale_orders ||--o{ sales : sale
```

ข้อมูล legal profile อยู่ใน system_settings (key company.profile); license history และ source receipt metadata อยู่ใน audit_logs (entity_id + action; เป็น logical reference ไม่ใช่ FK ใหม่). Temporary implementation นี้ใช้ RLS/privileges ที่มีอยู่แล้ว. ไม่มีการเพิ่ม global table หรือเปลี่ยน schema. ERD จริงฉบับเต็มอยู่ที่ database/docs/database-erd.md และ dictionary ในโฟลเดอร์เดียวกัน.

## Target ERD — ยังไม่ implement ห้ามใช้เป็น DDL

```mermaid
erDiagram
  business_groups ||--o{ group_memberships : approved
  organizations ||--o{ group_memberships : member
  organizations ||--o{ legal_profiles : historical
  branches ||--o{ branch_licenses : license
  customers ||--o{ customer_licenses : evidence
  business_groups ||--o{ shared_catalog_items : publish
  shared_catalog_items ||--o{ shared_catalog_units : packaging
  shared_catalog_units ||--o{ organization_unit_maps : explicit
  product_units ||--o{ organization_unit_maps : local
  organizations ||--o{ trade_relationships : counterparty
  trade_relationships ||--o{ intercompany_documents : authorized
  purchase_orders ||--o{ intercompany_documents : buyer_reference
  wholesale_orders ||--o{ intercompany_documents : seller_reference
  intercompany_documents ||--o{ shipment_manifests : dispatched
  shipment_manifests ||--o{ shipment_lots : packed
  shipment_manifests ||--o{ receipt_matches : confirmed
  goods_receipts ||--o{ receipt_matches : buyer_receipt
```

กลุ่มและ bridge เป็นขอบเขตสิทธิ์ใหม่ที่ต้องแยกจาก tenant tables; ERD นี้เป็น logical model ไม่ใช่ข้ออ้างให้ข้าม RLS หรือสร้าง cross-org FK แบบไม่ตรวจสอบ. ต้องออกแบบ access policy ทั้งสองฝ่ายและสิทธิ์กลุ่มโดยเฉพาะ.

## Incremental migration plan (ยังไม่ได้ apply)

1. ตรวจ catalog ของฐานเป้าหมายด้วย inspection role ที่อนุมัติ; ยืนยันนิยาม org, legal entity, branch, สต็อกเดิม และแผนแยกข้อมูล หากข้อมูลเดิมอยู่ org เดียว ห้ามย้ายรายการประวัติโดยเดา.
2. Backup และ restore rehearsal แยก; baseline จำนวนแถว, ผลรวม ledger/ยอดคงเหลือ, AP/AR/ภาษี, RLS, orphan FK และผลสอบทานเภสัชกร.
3. สร้างตารางใหม่แบบ additive ใน model.txt + source SQL, rebuild ด้วย Python แล้วสร้าง migration แยกสำหรับ upgrade. ห้ามใช้ schema.sql หรือ local.sql กับฐานที่มีข้อมูล. เครื่องรอบนี้ไม่มี Python ที่เรียกใช้ได้ (Windows alias เปิดไม่ได้, WSL access denied) จึงไม่ได้แก้ model/schema และยังไม่สร้าง migration ที่ไม่ได้ตรวจ.
4. ใช้ FK ภายใน org, mapping แยก, unique compound keys, NUMERIC decimal, timestamptz, audit append-only. Backfill metadata จาก settings/audit แบบไม่ลบต้นฉบับ; backfill เป็น batch มี checkpoint, reject report สำหรับข้อมูลไม่ครบ. ต้องอนุมัติ checksum ของ migration/rollback และ mapping รายแถวก่อนรัน.
5. Trade relationship แบบอนุมัติสองฝั่ง: buyer org+supplier และ seller org+customer. ใช้ bridge DTO ที่จำกัดข้อมูลและ immutable document version; server ไม่ใช้ client price หรือ approval identity. PO buyer และ SO seller ถือเป็นเอกสารแยก; explicit state machine และ idempotency ต่อ event, seller ปรับราคาด้วย price list, buyer ยอมรับ revision ก่อนอนุมัติ. ไม่ copy สต็อกหรือบัญชีอีกฝ่าย.
6. Dispatch ระบุ lot allocations/partial shipment; QR เป็น opaque identifier ที่ไม่มีข้อมูลอ่อนไหวหรือ payment confirmation, resolve เฉพาะ buyer authenticated ที่ตรง relationship + branch; scan เป็น draft ไม่ใช่การยืนยันรับ. Reconcile loss/returns/credit notes ด้วยธุรกรรมชดเชย.
7. Group dashboard ใช้ membership ที่ได้รับอนุมัติและรายงาน aggregation แยก; ไม่เพิ่มสิทธิ์ all_branches ให้ข้าม org. Consolidation ต้องตัดรายการ intercompany ตามหลักบัญชีที่ผู้ทำบัญชีรับรอง.
8. Rehearse ใหม่บน Windows PostgreSQL แยก: validate FK/index, positive/negative RLS, cross-org replay/duplicate, concurrency, blocked lots, partial shipment and return, rollback, fixed decimal rounding. Budget เบื้องต้นสำหรับ migration additive: lock_timeout 2s, statement_timeout 30s ต่อ DDL, backfill batch ที่วัดเวลาแล้ว; ไม่ใช่ค่าที่อนุมัติสำหรับ live. ตรวจเปรียบเทียบ ledger และ AP/AR หลังทุกช่วง; หากไม่ตรง หยุดและ restore ตาม rehearsal ที่อนุมัติ ไม่ลบข้อมูล.

## เอกสารกำกับและกฎหมาย

ตรวจสารบัญแบบฟอร์มจากกองยา อย.:

- https://drug.fda.moph.go.th/information-licensing-lic/category/lic6?page=2
- https://drug.fda.moph.go.th/ministerial-regulations/category/selling-modern-drugs

สารบัญแยกใบอนุญาตขายส่ง ข.ย.8 จากแบบบัญชีรับซื้อ 9, การขายยาควบคุมพิเศษ 10, การขายยาอันตรายบางรายการ 11, การขายตามใบสั่งยา 12 และรายงานตามประเภทที่กำหนด 13. ไม่ใช่ทุกการจัดส่งต้องใช้ทุกแบบ. ยังไม่ได้ตรวจครบทุกข้อ/ประกาศรายการยา/หน้าที่ของใบอนุญาตแต่ละร้าน/รูปแบบช่องข้อมูลและกำหนดส่งฉบับล่าสุดหรือเอกสารจริงของกิจการ. ให้เภสัชกรผู้รับผิดชอบและผู้ทำบัญชีตรวจรับก่อนเปิดการ enforce หรือ export แบบราชการ. ห้ามตีความข้อมูลใบอนุญาตที่บันทึกในรุ่นนี้ว่า verified.

## API เพิ่มเติม

ดู backend/docs/api-reference.md, backend/openapi.json และ Postman ที่ generate จาก route. POST ทุกตัวต้องส่ง Idempotency-Key, Bearer และ X-Branch-Id.

- GET/POST company/profile: admin; ชื่อ เลขภาษีรูปแบบ 13 หลัก (ไม่ตรวจเลขทะเบียนกับภาครัฐ) ที่อยู่
- GET/POST company/branch-licenses: admin; ประวัติสาขาที่เลือก ไม่แก้ไขย้อนหลัง
- GET/POST company/customer-licenses: customers; ประวัติหลักฐานลูกค้าใน org
- POST purchases/receive-batch: purchase; post PO เดิมแล้วรับหลายรายการผ่าน inventory ledger
- GET purchases/receipt-documents และ purchases/receipt-document: purchase; ดูตาม RLS ที่ใช้กับ goods_receipts
- POST purchases/recognize-document: purchase; optional AI, ไม่บันทึกสต็อก; input ไม่ถูกบันทึกเป็นภาพ, response draft ถูกเก็บตาม idempotency mechanism เดิม

## รายการตรวจรับก่อน pilot

- เปิด Web และ iPhone Expo Go จริง, ตรวจ scanner และ file picker บนเครื่องผู้ใช้
- ทดสอบข้อมูลสมมติในแต่ละ org, สาขา และ role รวมถึงการออกจากระบบ/กลับเข้าระบบอีก org
- ใช้ PO ตัวอย่างที่อนุมัติและมีหลายหน่วยบรรจุ; ยืนยัน stock ledger หลังรับ เทียบเอกสารและยอด AP
- ห้ามใช้กับข้อมูลภาคสนามหรือส่งเอกสารจริงให้ AI จนกว่าจะผ่านการอนุมัติข้อมูลและการตรวจรับ

## ผลการทดสอบรอบพัฒนา 26 ธันวาคม 2569

| รายการ | ผล |
|---|---|
| Backend lint/typecheck/build/spec | ผ่าน; OpenAPI 149 paths / 192 operations, Postman และ API reference สร้างจาก route |
| Backend Jest / Supertest | ผ่าน 33/33 บนฐานทดสอบแยก รวม package conversion, rollback, replay, concurrency, org/branch isolation, wrong unit/barcode, expired/recalled LOT, OCR mock/disabled |
| Database npm test | ผ่าน PostgreSQL 17.12; 3 local rehearsal stages, seeds, SQL/validation, race reserve/adjust, permission checks, 10 ERD; schema ไม่เปลี่ยน |
| Web lint/typecheck/build/Vitest | ผ่าน 6/6 unit tests; build มี warning เรื่อง annotation ของ dependency zod ซึ่งไม่ขัดขวาง build |
| Web Playwright E2E | ผ่าน 1/1 รวมขั้นตอน import TSV, รับหลาย LOT, ดูเอกสารตรวจรับจริง; รอบแรกต้องชี้ PLAYWRIGHT_BROWSERS_PATH ไปที่ Chromium ที่ติดตั้งไว้ |
| Mobile lint/typecheck/Expo export iOS + Web | ผ่าน; เป็นการ build bundle ไม่ใช่ทดสอบบน iPhone จริง |
| Mobile scanner | ผ่าน duplicate event suppression |
| Mobile HTTPS loopback | ผ่าน trusted CA, scanner, auth/admin/inventory/history และปฏิเสธ retail operation |
| Mobile shared workflow | ผ่านทั้ง 11 modules / 89 tabs ไม่มี failed tabs; รวม batch receiving และ source-document history, branch switch, RBAC/tenant negative tests; ทดสอบด้วย Expo Web ไม่ใช่กล้อง iPhone |

ข้อจำกัด: ไม่ได้ deploy/แก้ AWS, ไม่ได้รัน SQL กับฐานร่วม, ไม่ได้ตรวจ provider AI จริงหรือ accuracy ของ OCR จริง, ไม่รับรองข้อกำหนดกฎหมาย, การเปลี่ยนโครงสร้างกลุ่มและ cross-org workflows ยังต้องทำในรอบถัดไป. ผลชุด UI รอบแรกมี locator ที่ตรงมากกว่าหนึ่ง control; แก้ตัวเลือกทดสอบให้ตรง combobox แล้ว.
