# Prompt ส่งต่อ PharmaOS ให้ Developer / Codex

ส่งข้อความในส่วน Prompt ด้านล่างให้เพื่อนพร้อมสิทธิ์เข้าถึง GitHub ทั้ง repo หลักและ submodules (ไม่ส่งรหัสผ่าน, API key, ไฟล์ฐานจริงหรือ SSH key)

## วิธีเริ่มต้น ก่อนวาง Prompt

เปิดเครื่องที่มี Git, Node.js 22.18+ และ PowerShell บน Windows (ฐานทดสอบเดิมใช้ Embedded PostgreSQL Windows). GitHub repositories เป็น submodules แยกกัน ต้องได้รับสิทธิ์อ่านครบ และสิทธิ์เขียนเฉพาะที่จำเป็น.

```powershell
git clone --recurse-submodules https://github.com/porlaaa/pharmaos.git
Set-Location pharmaos
git submodule update --init --recursive
git status
git submodule status
```

หากมี clone อยู่แล้ว ให้ตรวจงานค้างและใช้ git pull --ff-only ก่อน git submodule update --init --recursive โดยอย่าทับ local changes. ตรวจว่าบน GitHub มี commit ล่าสุดตาม repo หลักชี้อยู่จริง (หากเจ้าของยังไม่ push ให้รอเผยแพร่ก่อน).

## Prompt (คัดลอกทั้งหมด)

คุณคือ Full-stack Developer ที่จะรับช่วงต่อโปรเจกต์ PharmaOS ของธุรกิจร้านยาครอบครัว ทำงานจาก repository https://github.com/porlaaa/pharmaos โดยใช้โค้ดปัจจุบันเป็น Source of Truth ไม่สร้างระบบใหม่ทับของเดิม ให้ลงมือพัฒนาและทดสอบจริงเป็นระยะ ไม่ใช่แค่เสนอแผนหรือ mock screens.

### บริบทธุรกิจ

- บริษัทศูนย์กลางจัดซื้อและค้าส่ง ซื้อสินค้าจาก supplier แล้วกระจายไปยังร้านยาในเครือและลูกค้าขายส่งภายนอก
- ร้านในเครือแยกนิติบุคคลและคาดว่าแยกใบอนุญาต จึงต้องมีบัญชี สต็อก สิทธิ์และเอกสารแยกกัน ลูกค้าภายนอกไม่ต้องสมัคร PharmaOS
- ใช้ Web (React/Vite) และ Mobile (Expo React Native, shared management UI) กับ REST API NestJS และ PostgreSQL เดียวกัน โดยมือถือไม่มี retail POS
- เน้นการรับสินค้าเริ่มจากใบส่งสินค้าของ supplier ตรวจรับจริงในโกดัง ไม่ต้องสแกนทีละขวดหาก barcode/หน่วย/LOT ตรงกัน
- SKU = สินค้า, barcode = หน่วยบรรจุ, LOT = ล็อตผู้ผลิต, receipt layer = ชั้นรับเข้าที่มีต้นทุน/ราคาของตนเอง. ไม่สับสน barcode กับ serial number. สินค้าเดิมใช้ barcode เดิมและ alias ใหม่ร่วมกันได้เมื่อยืนยัน identity และ package ถูกต้อง
- ราคาเก่าต้องคงอยู่สำหรับ stock เก่า ราคาที่ตั้งใหม่ใช้กับ stock ใหม่ แยกต้นทุนและราคาขาย รวมหลายราคาในบิลเดียวกันได้; FEFO ก่อน FIFO ตาม implementation ปัจจุบัน. ล็อตหมดอายุ/เรียกคืนห้ามตัดขาย

### ตรวจโครงการก่อนแก้ไข

1. อ่าน AGENTS.md ของ root และแต่ละ repo ที่มี, README.md, docs/HANDOFF-TH.md, docs/DOCUMENT-FIRST-LOT-PRICING-TH.md, docs/WORKSPACE-UX-TH.md, docs/MULTI-COMPANY-DISTRIBUTION-TH.md และ docs/WORKFLOWS-TH.md
2. ตรวจ git status, branch, remote, submodule SHA, schema/model.txt/source SQL, migrations, API docs, frontend และ mobile. เก็บงานที่มีอยู่ ห้าม reset/force checkout/force push
3. ตรวจว่าอะไรทำงานจริงแล้ว ห้ามสร้างโมดูลซ้ำกับ route เดิม. ระบุช่องว่างและ dependency.
4. ติดตั้งจาก package-lock ตาม README โดยไม่ใช้ credentials ของเจ้าของ. เปิดฐาน Clean ใหม่แบบแยกจากฐานที่มีข้อมูลและทำ baseline tests.
5. เอกสารเก่าบางฉบับระบุผลก่อนเปลี่ยน schema: ให้เชื่อผลทดสอบล่าสุดกับ source code ปัจจุบัน และรายงานผลใหม่ตามจริง.

### สถานะล่าสุด (27 ธันวาคม 2569)

- มี workspace แยก Central Distribution, Affiliated Pharmacy และ Group Administration ใน UI ตาม role; ยังไม่ใช่ multi-company data model ครบวงจร
- มี Clean onboarding คง role/admin/branch/warehouse/categories/price lists สำหรับ local fixture ใหม่ ไม่ล้างฐานเดิม
- มีการ import เอกสาร XLSX/TSV เป็น draft, OCR JPEG suggestions (ต้องตั้ง AI และตรวจด้วยคน), inline supplier registration, unknown barcode registration/link alias/new pack, preserve draft, mixed receiving, document references
- มี price snapshots ต่อ batch/unit/list, same LOT หลาย receipt layers, quote allocations, Backend authoritative price, mixed price on one bill, immutable financial history, recall ครอบคลุมทุกชั้น LOT
- ทดสอบ Backend 35/35, Frontend 10/10, Browser E2E flow/clean ผ่าน รวม XLSX จริง, Database PostgreSQL 17.12 108 ตาราง 6 views 285 FK 460 indexes, migration rehearsal/rollback/RLS/concurrency ผ่าน, Expo management 11 modules/89 tabs, scanner/HTTPS และ iOS export ผ่าน (ผลจากรอบเดิม ต้อง rerun)
- มี database/migrations/lot-pricing-candidate.sql เป็น candidate เฉพาะจาก schema เดิมที่ตรวจและซ้อมในฐานสมมติ ไม่เคย apply กับฐานผู้ใช้จริง. อ่าน migration plan ก่อนทุกครั้ง. ผลทดสอบไม่ใช่การรับรอง RDS/Production/อย.

### Roadmap ที่ต้องทำต่อ (ดำเนินเป็น PR ย่อย เริ่ม P0)

**P0: Product, LOT, pricing และ opening stock**
- เพิ่ม workflow เลิกใช้/แก้ barcode mapping ที่ผิดแบบมี audit, ไม่ลบประวัติและไม่ทำให้รหัสใช้กับสินค้าผิดตัว; validate tenant ownership, duplicate race, permission; กำหนดให้ barcode เก่าที่เป็น alias ถูกต้องยังใช้ได้
- เพิ่ม workflow ปรับราคาขายเฉพาะ receipt layer ที่รับบันทึกแล้วแบบได้รับอนุมัติและ versioned history โดยคง invoice/receipt/return เก่า, ไม่แก้ historical transaction, ไม่เปลี่ยน cost หรือยอดสต็อก. พิจารณาบิลพักและ concurrent sale; ให้ backend คิดราคาเท่านั้น; ทดสอบ 10 บาทหมดแล้วเปลี่ยน 12, ถ้าล็อตใหม่หมดอายุก่อนให้ FEFO ตามเดิม. อย่าเปลี่ยนกติกาโดยพลการ
- หน้าดู stock และราคาต่อ product/unit/warehouse/receipt layer แสดง LOT, วันหมดอายุ, จำนวนคงเหลือ, ต้นทุนสำหรับผู้มีสิทธิ์, ราคาขายปลีก/ส่งและวันที่มีผล; แยก default price สำหรับ receipt ใหม่จาก price ของ stock ปัจจุบัน
- Opening stock จากโปรแกรมเก่า/Excel: mapping barcode+unit+LOT+expiry+cost+quantity, review/dry run, validate duplicate, transaction + ledger, idempotency, reconciliation report, ป้องกันรับเข้าซ้ำ. ไม่ทำ opening stock ผ่านการสร้าง PO ปลอม
- UX ให้เริ่มจาก document/import แล้วสแกนหนึ่งครั้งต่อสินค้า/หน่วย/LOT และกรอกจำนวน; ลดขั้นตอนโดยไม่ข้าม approval/permission. เทส 100 ขวด, mixed cartons, หลาย LOT, alias, case เปลี่ยนขนาดบรรจุ
- จัดชุด UAT แบบไม่ใช้ข้อมูลจริง (หรือไฟล์ anonymized ที่เจ้าของอนุญาต) สำหรับร้านนำร่อง 50–100 SKU

**P1: Supplier documents**
- ปรับ mapping เอกสาร supplier หลายรูปแบบและจำรหัส supplier ต่อสินค้า/หน่วย, รองรับ XLSX/CSV/PDF/ภาพ, OCR เป็น draft เท่านั้น; ไม่ส่งข้อมูลอ่อนไหวไปบริการ AI โดยไม่มีอนุญาต
- ต้นทาง document header/lines, matching, review mismatch, quantity ขาด/เกิน/เสียหาย, partial receiving, supplier returns, duplicate docs, audit และ idempotency. ไม่ให้ AI เดาข้อมูลแล้ว commit อัตโนมัติ.

**P2: Multi-company & central distribution**
- ตรวจ domain เดิมก่อนทำ additive schema: business groups, memberships, company/legal entity, license/location, shared catalog ที่ map ไป local product/unit/barcode, RBAC/RLS per company/branch; ห้ามใช้แค่ UI workspace เพื่ออ้างว่า data isolation ใช้งานจริง
- Intercompany linked PO/SO โดย buyer/seller มีเอกสารอิสระ ใบอนุญาตและบัญชีแยก, กลไกยินยอมสองฝ่าย, explicit state machine, price server-side, external wholesale customer without account
- Picking/packing/shipping partial lots, QR แบบ opaque document identifier + authenticated receiving (QR ไม่ใช่ approval/payment), delivery/returns/credit notes, group reporting with authorization และตรวจยอดระหว่างบริษัท
- รักษา stock/ledger และ permission เดิม; test ข้ามบริษัท/สาขา, scoped IDs, linked-doc retries, concurrent stock, no price leakage, independent accounting

**P3: Finance & compliance**
- ตรวจ official Thai FDA/ราชกิจจานุเบกษา ฉบับที่ใช้จริง สำหรับ ข.ย.9–ข.ย.13 ใบอนุญาตและข้อกำหนดตามประเภทกิจการก่อน implement; จัด source/date/ข้อกำหนดที่ยืนยันได้และให้เภสัชกร/บัญชีตรวจรับ ห้ามเดาหรือบอกว่าผ่าน compliance หากยังไม่ได้ตรวจ
- AP/AR, invoice, credit/debit notes, tax/ledger/reconciliation, costing and profit by SKU/lot/company; export สำหรับบัญชี; verify rounding/returns/retries

**P4: Pilot & production readiness**
- ทดลองหนึ่งสาขาด้วยข้อมูลที่ได้รับอนุญาตก่อนย้ายระบบจริง; hardware scanner, iPhone Expo Go พร้อม HTTPS, label/receipt printer, offline/error recovery, concurrent operators, usability dark/light/responsive
- backup/restore rehearsal, monitoring, deployment checklist, security test. ยังไม่แก้ AWS หรือ deploy production ในงานนี้ จนกว่าเจ้าของอนุมัติ

### กฎด้านเทคนิคและความปลอดภัย (บังคับ)

- ใช้ React/Vite, Expo, NestJS modular monolith, PostgreSQL และ REST API เดิม. Web/Mobile parity ยกเว้น retail POS บน Mobile
- Server-side authorization + Zod, parameterized pg queries, transaction-local actor/org/branch ผ่าน non-owner role, RBAC/RLS, scoped FK, explicit decimal strings/NUMERIC, Idempotency-Key สำหรับธุรกรรม, immutable ledger/audit, ไม่รับ sale price/approval identity/QR payment confirmation จาก client
- ห้ามล้าง/ลบข้อมูลเดิม, truncate/reset/drop table, destructive migration, disable/weaken RLS, hard-code secrets, push key/.env/db dumps/real customer data, แก้ AWS/IAM/RDS/network, รัน local.sql/seeds/bootstrap กับฐานร่วม/จริง
- schema เปลี่ยนที่ database/scripts/model.txt และ source SQL แล้ว rebuild Python. ใช้ migration เพิ่มทีละส่วน, reviewed checksums/backups/restore rehearsal/lock+transaction budgets และ validations; ต้องได้รับอนุมัติก่อนรันกับฐานจริง. ทำเฉพาะ isolated test DB
- อย่าสรุปว่า AI, physical iPhone, compliance, production load ผ่านหากไม่มีหลักฐาน. ขอข้อมูลจากเจ้าของเมื่อการตัดสินใจธุรกิจ/ข้อกฎหมายยังไม่ชัด

### การทดสอบและ deliverables ทุก PR

- Backend: npm run lint, npm run typecheck, npm run build, npm test, npm run spec; regenerate OpenAPI/Postman/API reference
- Database: npm test และตรวจ ERD/dictionary/generated SQL, migration rehearsal, rollback/retry, race conditions, cross-company/branch and permissions
- Web: npm run lint, npm run typecheck, npm run build, npm test, npm run e2e (clean and regular workflows)
- Mobile: npm run lint, npm run typecheck, npm run build, npm test, npm run test:scanner, npm run test:https. รัน Browser E2E กับ Mobile shared sequentially เพื่อหลีกเลี่ยงพอร์ต 35173 ชนกัน
- Thai docs: summary, file list, actual test commands/results, risks/blockers, ERD, gap analysis, incremental migration plan, API documentation and recovery steps
- ใช้ branch feature/..., PR ย่อยต่อ repo; push และ merge child repositories ก่อนอัปเดต gitlink ใน root. ห้าม force push. แจ้ง SHA ของทุก repo และสิ่งที่ยังไม่ได้ verify.

เริ่มจาก audit + baseline แล้วทำ P0 เป็นลำดับแรก. ทำงานเป็น iteration ที่ทดสอบได้จริงและรายงานผลภาษาไทย อย่าข้ามไปทุก phase พร้อมกัน. หากเจอ blocker ให้ทำส่วนที่ทำได้และบอกสิ่งที่ต้องให้เจ้าของตัดสินใจอย่างชัดเจน.
