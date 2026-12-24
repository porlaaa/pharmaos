# PharmaOS API

Node.js 22, NestJS 11, TypeScript strict และ PostgreSQL ทำงานเป็น modular monolith หนึ่ง process พอร์ต 3000 เลือก pg เพื่อใช้ trigger, composite FK, RLS และฟังก์ชัน FEFO จากฐานเดิมโดยตรง ไม่มี ORM ที่แก้โครงสร้างอัตโนมัติ

## โครงสร้าง

- backend/src/app.ts ประกอบ Nest modules จากกลุ่ม route สร้าง controller จาก method, schema และสิทธิ์ชุดเดียวกัน ใช้ Helmet, CORS ตาม origin เดียว, rate limit ต่อ process, structured log เฉพาะ method, route, status และเวลา ห้ามเพิ่ม header, body หรือ query string ลง log
- core.ts ใช้ pool 8 connections เวลารอ connection 4 วินาที lock 4 วินาที statement 12 วินาที ใช้ transaction ต่อคำขอและตั้ง context แบบ local ค่าจึงไม่ติดไปยังผู้ใช้ถัดไป ทุก query ส่งค่าผ่าน parameters ชื่อตารางและคอลัมน์ของ helper ต้องมาจากโค้ดหรือ Zod strict shape เท่านั้น
- auth.ts ดึงสิทธิ์ใหม่ทุกคำขอ catalog.ts ดูแลสินค้าและราคา stock.ts และ purchase.ts เขียน ledger sales.ts ดูแลบิล ลูกหนี้ และคืนเงิน reports.ts อ่านยอดตามวันกรุงเทพฯ spec.ts สร้างเอกสารจาก route ที่ลงทะเบียน
- เปิด /docs ใน development และ /api/v1/health/live, /api/v1/health/ready สำหรับตรวจ process กับ role และตารางเสริม readiness ไม่ได้พิสูจน์ว่า schema ทุกส่วนถูกต้อง

## การเข้ากันได้

เดิมมี 93 ตาราง เพิ่มเฉพาะในฐานใหม่ผ่าน backend/local.sql จำนวน 5 ตาราง ได้แก่ api_passwords, api_requests, api_dispatch, api_qr และ api_cashiers เพิ่ม credit_used เพื่ออ่านวงเงินรวมข้ามสาขาภายในองค์กร และเปลี่ยน project_balance เป็น SECURITY DEFINER บนฐานทดสอบเท่านั้น เพื่อจำกัดสิทธิ์ผู้ใช้ API ในการแก้ยอดโดยตรง ต้องทบทวน owner และ search_path ก่อนออกแบบ migration จริง ไม่มีการเปลี่ยนไฟล์ SQL หรือ migration เดิม

## ขอบเขต MVP

รองรับรายการหลายบรรทัดใน PO และ POS แต่ละการรับของต่อหนึ่งบรรทัดหนึ่งล็อต เอกสารโอนหนึ่งล็อต การคืนทั้งบิล และการขายส่งจาก order ไป checkout ยังไม่มี worker, payment provider, ระบบอีเมล หรือ API ภายนอก ออกแบบให้ frontend เป็นผู้เรียก REST โดยตรงและตรวจสิทธิ์ซ้ำบน server เสมอ
