# Backup และ recovery

ก่อนเปลี่ยน RDS ให้ DBA ตรวจ retention, latest restorable time, สิทธิ์ KMS และพื้นที่เก็บ กำหนด RPO/RTO และช่วงหยุดเขียนร่วมกับกิจการ ขออนุมัติค่าใช้จ่ายก่อนสร้าง snapshot หรือ restore ไป instance แยก บันทึกเวลา UTC ก่อน DDL ยืนยัน snapshot พร้อมใช้และซ้อมคืนในสภาพแวดล้อมแยก

ตัวอย่างสำรองเพิ่มเติมหลังอนุมัติ ใช้บน EC2 ที่เข้ารหัสและมีพื้นที่เพียงพอ ตั้งค่า PGHOST, PGPORT, PGSSLROOTCERT, PGSSLMODE=verify-full, PGDATABASE และ PGUSER สำหรับ backup ที่มองเห็นครบ ตรวจ pg_dump รุ่นไม่เก่ากว่า server

```bash
set -eu
umask 077
dest=$(mktemp -d "$HOME/pharma-backup.XXXXXXXX")
pg_dump -W -Fc --file="$dest/prechange.dump"
pg_restore --list "$dest/prechange.dump" >"$dest/manifest.txt"
sha256sum "$dest/prechange.dump" >"$dest/SHA256"
```

ตรวจ manifest อย่างเดียวไม่ยืนยันว่ากู้ได้จริง ซ้อม pg_restore --exit-on-error บนฐานเปล่าที่ได้รับอนุมัติ ตรวจจำนวน ความสัมพันธ์ ยอดสต็อก ยอดรับและคืนเงิน และสิทธิ์แยกต่างหาก เก็บสำเนาเข้ารหัสนอกเครื่องตามอายุที่อนุมัติ

เมื่อเกิดข้อผิดพลาดให้หยุดการเขียน rollback transaction ที่ยังเปิด เก็บหลักฐานและใช้แอปรุ่นก่อนที่ยังเข้ากันได้ สำหรับรายการที่ commit แล้วใช้ forward fix ที่ผ่านการตรวจ หรือ PITR ไปจุดใหม่หลังอนุมัติ กระทบยอดธุรกรรมระหว่างช่วงก่อนเปลี่ยนปลายทาง ห้ามทับฐานเดิม
