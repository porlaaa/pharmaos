# เตรียมใช้งาน AWS ยังห้าม deploy

ไม่มีการเชื่อมต่อหรือเปลี่ยน AWS ในงาน Backend นี้ ยังต้องยืนยัน database, version, grants และความเข้ากันได้กับ RDS ผ่าน [ขั้นตอน inspection](database-security.md) ห้ามใช้ backend/local.sql, setup.cjs, local bootstrap หรือ seed บน RDS

## Local Compose

ใช้ infrastructure/compose.yaml บนเครื่องพัฒนาที่ติดตั้ง Docker ตั้งค่า environment เฉพาะ local ตาม [ตัวอย่าง](https://github.com/porlaaa/pharmaos-backend/blob/main/.env.example) เลือก POSTGRES_PASSWORD, JWT_SECRET และ PGPASSWORD แยกกัน สุ่ม 32 bytes เป็น hex 64 ตัวสำหรับแต่ละค่า เลือก DEMO_PASSWORD สำหรับ demo-1 ยาว 12 ตัวขึ้นไปไม่เกิน 72 bytes เก็บในไฟล์ infrastructure/.env ที่ Git ละเว้นและจำกัดสิทธิ์อ่าน

```powershell
Set-Location D:\pharmaos\infrastructure
docker compose up --build
docker compose stop
```

Compose ใช้ network namespace ของ db เพื่อให้ init ผ่านเงื่อนไข loopback เผยแพร่เฉพาะ API ผ่าน 127.0.0.1:3000 ใช้ volume เดิมเมื่อเริ่มครั้งต่อไป จึงต้องใช้ secrets เดิม การตั้งค่าชุดนี้ยังไม่ได้ทดสอบจริง

## Preflight สำหรับ RDS

- ตรวจ pinned SSH host และ instance ID ใน ap-southeast-2 ตรวจชื่อ RDS กับ CA ของ AWS ภูมิภาคจริง ใช้ PGSSLROOTCERT เป็น path ที่ service อ่านได้ ตั้ง PGHOST เป็น DNS เต็ม, PGPORT=5432, PGDATABASE ที่ยืนยันแล้ว, PGUSER=pharma_api และ NODE_ENV=production โค้ดบังคับ certificate verification และ hostname ผ่าน Node TLS สำหรับ production ให้ secret provider ส่ง PGPASSWORD และ JWT_SECRET สิทธิ์จำกัด ห้ามใช้รหัสของผู้ดูแล
- ออกแบบ role และ delta ใหม่จาก catalog จริง จำกัด DML รายตารางและคอลัมน์ จำกัดการอ่านข้อมูลบุคคลและฟังก์ชัน ทดสอบ negative permissions และการข้ามสาขาก่อนอนุมัติ ตัวอย่างสิทธิ์ใน local.sql เป็นเพียงจุดเริ่มต้น มี SELECT กว้างและใช้ SECURITY DEFINER ในฐานแยก ห้ามยกไปใช้จริงตรง ๆ
- ทำ [backup และซ้อม restore](database-backup-recovery.md) ขออนุมัติค่าใช้จ่ายและ checksum เฉพาะ release ก่อนเปลี่ยนจริง ใช้ [แผน migration](database-migration-plan.md) พร้อม preflight, change ที่เขียน ledger และ validate ที่หยุดเมื่อผิดพลาด
- release.sh (เก็บแยกภายใน) เป็นเครื่องมือสำหรับ DBA บน EC2 เฉพาะชุดที่รองรับ transaction เดียว ตั้ง PGUSER เป็นผู้ทำ migration แยก ตั้ง APPROVED_MANIFEST_SHA256 จากใบอนุมัติ ใช้ SHA256SUMS ที่สร้างจาก sha256sum preflight.sql change.sql validate.sql ตามลำดับ ตรวจ path และเนื้อหาก่อนเรียก sh release.sh กับ directory ที่ล็อกการเขียนแล้ว ไม่มี release ที่อนุมัติในโปรเจกต์
- Build จาก backend/Dockerfile โดยไม่รวมไฟล์ลับ เปิด API ผ่าน reverse proxy เฉพาะ localhost ใช้ [Nginx snippet](https://github.com/porlaaa/pharmaos-infrastructure/blob/main/nginx.conf) ภายใน TLS server ที่ผ่านการตรวจแล้ว ตั้ง proxy trust ให้ตรงกับระบบจริงก่อนใช้ rate limit ต่อผู้เรียก ทดสอบ CORS, key rotation, logging, health, rollback และขนาด pool รองรับโหลดจริงก่อนเปิดให้บริการ
