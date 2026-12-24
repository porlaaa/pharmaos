# วิธีทดสอบ Backend

ใช้ Windows x64, Node 22.18.0, npm 10.9.2 และ PostgreSQL 17.12 จากแพ็กเกจที่ล็อกรุ่นไว้ ไม่ต้องใช้ Docker สำหรับการทดสอบชุดนี้

```powershell
Set-Location D:\pharmaos\backend
npm.cmd ci --ignore-scripts --no-audit --no-fund
npm.cmd run lint
npm.cmd run typecheck
npm.cmd test
npm.cmd run spec
```

test เรียก build ก่อนรัน Jest และ Supertest เปิด PostgreSQL เฉพาะ 127.0.0.1 บนพอร์ตที่ OS จัดให้ สร้างฐานใหม่ใน TEMP ทุกครั้ง รัน SQL เดิม ตามด้วย seed และ local.sql ใช้ owner สำหรับ setup กับ assertions เท่านั้น เส้นทาง HTTP ใช้ pharma_api ตัวทดสอบปิด server หลังจบและเก็บ directory ทดสอบที่ปิดแล้วไว้

## ผลที่รัน 18 ธันวาคม 2026

ผ่าน lint ของ src, TypeScript strict, build และ 14 tests ใน Jest หนึ่ง suite ประกอบด้วยการปัดเศษ และ HTTP/integration ที่ใช้ fixture ร่วมกัน ไม่ควรรันทดสอบบางกรณีแบบข้ามขั้น

1. ปัดเศษต่อบรรทัด
2. Health, 401, refresh token ใช้ครั้งเดียวและ logout
3. สิทธิ์พนักงาน ขอบเขตสาขา องค์กรและคอลัมน์ที่ไม่ได้อนุญาต
4. สินค้า บาร์โค้ดซ้ำ rollback หน่วยและ import
5. PO หน่วยกล่อง รับบางส่วน รับเกิน ลองซ้ำ คืนผู้ขาย
6. โอน รับซ้ำ ปรับยอดติดลบ จอง ปล่อย และ FEFO
7. ปฏิเสธจองล็อตหมดอายุ เรียกคืน และคลังผิดสาขา
8. ขายสด key ซ้ำ payload ต่าง ใบเสร็จ คืนเงิน audit และลูกหนี้
9. QR pending ไม่ยืนยันเอง
10. ราคาส่ง วงเงิน การจัดสรรเงินและยอดเกิน
11. สองคำขอ POS ขายครั้งละ 6 จาก 8 สำเร็จครั้งเดียว เหลือ 2 หน่วย
12. เรียกรายงานทุกกลุ่ม ตรวจยอดขายสุทธิเทียบยอดรับสุทธิของ fixture และรัน validate.sql
13. ปฏิเสธยาควบคุมก่อนอนุมัติและผ่านเมื่อเภสัชกรสาขานั้นอนุมัติ
14. เปิดปิดกะ เงินสดคืนสุทธิศูนย์ นับสินค้า ตรวจการจอง เรียกคืนและตรวจ ledger ซ้ำ

แยกรัน build.py และ npm test ระดับ root บนสำเนาเพื่อรักษารายงานเดิม ผ่านการซ้อม migration, seed สองรอบ, role checks, concurrency, validation และ Mermaid 10 ไฟล์ รวมถึงการปฏิเสธขายยาหมดอายุและล็อตเรียกคืนที่ระดับ SQL

HTTP smoke test ที่พอร์ต 3000 ผ่าน GET /api/v1/health/ready และ /docs ทั้งคู่ตอบ 200 หลังทดสอบปิด process แล้ว ไม่ได้ตรวจครบทุก endpoint ทีละรายการ ไม่ได้ทดสอบโหลดจริง Docker, Nginx, RDS หรือ webhook จริง
