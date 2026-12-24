# แผนเปลี่ยนฐานข้อมูล

**ยังไม่อนุมัติ RDS** ไม่มี DDL สำหรับอัปเกรดที่สร้างจาก RDS จริง ห้ามคัดลอก SQL จาก local ไปใช้กับตารางที่มีอยู่

## การซ้อมในเครื่อง

|ไฟล์ภายใต้ database/migrations/local|เงื่อนไขและการเปลี่ยนแปลง|ตรวจผลและการกู้คืน|
|---|---|---|
|001_tables.sql|ฐานเปล่า pharmaos_rehearsal เพิ่ม schema ตาราง คีย์และ check|ตรวจ sales และย้อน transaction ถ้าล้มเหลว|
|002_relationships.sql|ผ่าน 001 เพิ่ม FK และ indexes|ตรวจ catalog และรัน validate บน target ทดสอบ หากล้มเหลวคง 001|
|003_posting_and_policies.sql|ผ่าน 002 เพิ่ม trigger, function, view และ RLS|ตรวจ stock_value ทดสอบ rollback และลงซ้ำได้|

ทุกขั้นใช้ transaction จาก runner มี DDL lock บนวัตถุใหม่ ไม่มี traffic หรือข้อมูลเดิม ไม่มี downtime ของกิจการ ลำดับนี้ไม่ใช่แผนอัปเกรด RDS

## ก่อนออกเลข migration จริง

1. ยืนยัน database, owner, grants, search_path, รุ่น, extensions และขนาด ตรวจ snapshot และตัวเลขภายใต้สิทธิ์ที่ครบ ทำ mapping ต่อ entity ระบุ reusable, incomplete, missing, overlap หรือ unknown ตรวจ orphan, SKU/barcode ซ้ำ, NULL, ชนิดเวลาและหน่วยเงิน ไม่เดาแถวทดสอบ
2. ตรวจตารางติดตาม migration เดิม เลือก ledger ระดับฐานก่อนเพิ่มกลไกใหม่ บันทึก version, SHA-256, ผู้ดำเนินการและเวลาใน transaction เดียวกับการเปลี่ยนแปลง กัน runner ซ้อนด้วย advisory lock ปฏิเสธ checksum หรือ baseline ต่าง
3. เพิ่มเฉพาะสิ่งที่ขาด ใช้ nullable ก่อน backfill ทีละชุดตาม PK เก็บ mapping และจุดเริ่มใหม่ ตรวจยอดเก่ากับใหม่แยก org/branch/lot/day การย้ายยอดยกมาใช้ movement ที่อ้างแหล่งเดิม ไม่ลงยอดซ้ำ ตรวจข้อมูลที่แปลงไม่ได้กับเจ้าของข้อมูล
4. ทยอยเพิ่ม FK และ CHECK แบบ NOT VALID แล้ว VALIDATE เมื่อแก้ผลต่างที่ได้รับอนุมัติ ตรวจ unique ก่อนสร้าง index ตารางใหญ่พิจารณา CREATE INDEX CONCURRENTLY คนละขั้นนอก transaction พร้อมตรวจ indisvalid ล็อกหนักให้กำหนดช่วงหยุดเขียน ใช้ lock_timeout สั้นและหยุดเมื่อเกิด contention
5. รัน regression บนสำเนาที่ปกปิดข้อมูล ทดสอบ deploy และ revert แอปโดยคงโครงสร้างเดิม เปลี่ยนจุดอ่านหลังเทียบครบ ห้ามลบข้อมูลหรือคอลัมน์เก่าอัตโนมัติ
6. ทุกไฟล์จริงต้องมีวัตถุประสงค์ dependency, preflight ที่หยุดเมื่อผิดรุ่น, SQL, แผนรักษาข้อมูล transaction, เวลา lock และ downtime, คำสั่งตรวจผล, วิธีคืนระบบ และ checksum ส่งขออนุมัติพร้อมหลักฐาน backup ก่อนรัน

[กู้คืน](database-backup-recovery.md) · [แนวทางก่อนนำขึ้นระบบ](aws-deployment.md)
