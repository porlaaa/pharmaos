# ขอบเขตความปลอดภัย

- SSH ใช้ known_hosts และ IdentitiesOnly ตรวจ Instance ID ซ้ำจาก cloud-init การตรวจนี้อาศัยความเชื่อถือของ host key ที่บันทึกเดิม ไม่ได้ยืนยัน fingerprint ครั้งแรกย้อนหลัง
- ใช้ CA จาก AWS truststore ภูมิภาค Sydney ตรวจ hostname และ chain ด้วย verify-full ทุกครั้ง หมุน CA โดยทดสอบไฟล์ใหม่ก่อนสลับ ห้ามฝัง secret ลง SQL หรือ environment ตัวอย่าง
- แยกเจ้าของ DDL, migration runner, backend, ผู้อนุมัติเภสัชกร และรายงาน ไม่มี GRANT ให้แอปใน bootstrap ตรวจ PUBLIC CREATE บน schema เก่าและ PUBLIC EXECUTE บน routine ก่อนเปิดใช้ ไม่ให้ backend เป็น owner, BYPASSRLS หรือสมาชิกกลุ่มผู้ดูแล
- verify_permissions.sql ปฏิเสธ membership ทั้งหมดรวมถึงกลุ่มอ่านอย่างเดียวที่ยังไม่ตรวจ ตรวจสิทธิ์จาก PUBLIC, สิทธิ์คอลัมน์, owner, sequence, CREATE, และ SECURITY DEFINER ของแอปที่เรียกได้ ต้องตรวจ extension, สิทธิ์ระบบและผลกระทบของ routine เองด้วย บัญชีที่ผ่านอาจยังไม่มี SELECT ครบ ตรวจ can_select และ RLS แยกเสมอ
- RLS ต้องใช้ transaction และ set_config แบบ local สำหรับ app.org, app.branch, app.actor หลังตรวจ employee_branch_assignments และ RBAC ตั้ง app.all_branches เฉพาะงานส่วนกลางที่อนุญาต ค่าเหล่านี้เปลี่ยนได้โดยผู้ใช้ SQL จึงต้องให้ backend ที่เชื่อถือได้เป็นผู้ควบคุม ห้ามเปิด SQL ตรงให้ลูกค้า เจ้าของตารางข้าม RLS ได้ ใช้ role แยกใน QA
- จำกัดตารางบัญชีและงานส่วนกลางตามสิทธิ์ ห้ามให้แคชเชียร์เขียน approvals, แก้ recalled, แก้ balances หรืออ่าน token digest สร้างทางเข้าการลงบัญชีแบบจำกัดสิทธิ์และตรวจ actor ก่อนเปิด production เพราะ trigger เป็น invoker ต้องใช้สิทธิ์เขียน projection และ audit ทดสอบสิทธิ์จริงก่อนปล่อย
- เก็บเพียง reference ใบสั่งยาและผู้อนุมัติ ไม่เก็บข้อมูลผู้ป่วยใน log ตรวจอายุการเก็บ การเข้ารหัส แผนเพิกถอน session และนโยบายข้อมูลกับผู้รับผิดชอบ ตรวจ audit ครอบคลุมงานที่เหลือก่อนใช้งานจริง
