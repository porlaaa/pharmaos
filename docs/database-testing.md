# ทดสอบเป้าหมายในเครื่อง

ใช้ Windows x64, Node 22, Python 3.11 ขึ้นไป รันจาก D:\pharmaos

```powershell
npm.cmd --prefix database ci --ignore-scripts --no-audit --no-fund
python database/scripts/build.py
npm.cmd --prefix database test
```

build.py สร้าง schema.sql, tables.json และไฟล์ซ้อม 3 ขั้นจาก model.txt กับ SQL ฝั่งธุรกิจ เก็บการแก้ที่ต้นฉบับ ไวยากรณ์ model ใช้ ! สำหรับ unique ระดับองค์กร ? สำหรับ nullable และชื่อ table หลังเครื่องหมาย : สำหรับ FK กฎ + คือ unique หลายคอลัมน์ @ คือ composite FK

runner ล้าง PG environment ภายใน process ทดสอบ ใช้ binary ที่ล็อกรุ่นไว้ initdb ใหม่ใน TEMP ด้วย SCRAM และรหัสสุ่มครั้งเดียว ลบไฟล์รหัสชั่วคราวหลัง initdb ฟังเฉพาะ 127.0.0.1 พอร์ตสุ่ม ไม่มีทางเลือก host ภายนอก ปิด server เมื่อจบ เก็บโฟลเดอร์ทดสอบที่หยุดแล้วใน TEMP ไม่ลบข้อมูลทดสอบเดิม

1. สร้าง pharmaos_rehearsal ซ้อมติดตั้ง 001–003 ย้อน 003 และยืนยันว่า view ไม่เหลือก่อนลงใหม่
2. สร้าง pharmaos_dev ติดตั้ง schema.sql อ่าน catalog เพื่อสร้าง dictionary และ Mermaid อัปเดต gap baseline เฉพาะเมื่อไม่มีผลตรวจจริง
3. ลง seed สองรอบ ใช้ transaction marker ป้องกันซ้ำ ไม่ซ่อมข้อมูลที่ผู้ทดสอบแก้ไปแล้ว ชื่อและคีย์ธุรกิจคงที่ หลาย surrogate UUID และ created_at สร้างใหม่ตามฐาน
4. ทดสอบ assertions, rollback, EXPLAIN ANALYZE, ตรวจ reconciliation ก่อนและหลังการชนกันของสอง connections และตรวจ privilege ทั้งทางตรงและสืบทอด
5. ตรวจไวยากรณ์ Mermaid ไม่ได้ทำ visual regression

ผลทดสอบและแผน query เก็บไว้ใน database/reports/ เฉพาะเครื่อง
