# คู่มือ PharmaOS

เริ่มรับช่วงงานจาก [สถานะและงานค้าง](HANDOFF-TH.md) และ [Use case และ Workflow สำหรับตรวจรับ](WORKFLOWS-TH.md)

เริ่มที่ [วิธีเปิดระบบในเครื่อง](../README.md) แล้วเลือกหัวข้อตามงาน

| งาน | เอกสาร |
| --- | --- |
| สแกนและลงทะเบียนสินค้า | [Smart Barcode บนมือถือและเว็บ พร้อมผลทดสอบและข้อจำกัด](SMART-BARCODE-TH.md) |
| ใช้งานหน้าร้าน | [ภาพรวม](PharmaOS-Overview-TH.pdf) · [คู่มือผู้ใช้](PharmaOS-Customer-Guide-TH.pdf) · [สแกนบนมือถือ](mobile-scanning.md) |
| ตรวจขั้นตอนธุรกิจ | [คลังและล็อต](inventory-workflows.md) · [การเงิน](financial-workflows.md) · [สถานะฟังก์ชัน](foundation-checklist.md) |
| พัฒนาเว็บ | [โครงสร้างหน้าจอและการทดสอบ](https://github.com/porlaaa/pharmaos-frontend/blob/main/README.md) · [ภาพหน้าจอ](screens) |
| พัฒนามือถือ | [รายงาน Web-to-Mobile Parity](MOBILE-PARITY-TH.md) · [ตาราง 85 แท็บและสิทธิ์](MOBILE-TABS-TH.md) · [เปิดและทดสอบบน iPhone](../mobile/README.md) |
| เชื่อม API | [เปิด API](https://github.com/porlaaa/pharmaos-backend/blob/main/README.md) · [สถาปัตยกรรม](backend-architecture.md) · [สิทธิ์](authentication.md) · [รายการ API](https://github.com/porlaaa/pharmaos-backend/blob/main/docs/api-reference.md) · [ทดสอบ](backend-testing.md) |
| ออกแบบฐานข้อมูล | [โครงสร้าง](database-architecture.md) · [ERD](https://github.com/porlaaa/pharmaos-database/blob/main/docs/database-erd.md) · [พจนานุกรม](https://github.com/porlaaa/pharmaos-database/blob/main/docs/database-dictionary.md) · [ทดสอบ](database-testing.md) |
| วางแผนเปลี่ยนฐาน | [แผนพัฒนา](database-development-roadmap.md) · [เปรียบเทียบฐาน](https://github.com/porlaaa/pharmaos-database/blob/main/docs/database-gap-analysis.md) · [แผนย้าย](database-migration-plan.md) |
| ดูแลระบบ | [ความปลอดภัย](database-security.md) · [สำรองและกู้คืน](database-backup-recovery.md) · [แนวทาง AWS](aws-deployment.md) |

## ขอบเขตเอกสาร

เอกสารนี้อธิบายระบบสำหรับพัฒนาและทดลอง การตรวจระบบจริงต้องยืนยัน SSH host, EC2 instance, CA ของภูมิภาค และสิทธิ์ของบัญชีตรวจสอบเฉพาะก่อนเชื่อมต่อด้วย verify-full ต้องตรวจ catalog ก่อนออกแบบการเปลี่ยนแปลง และขออนุมัติแผนพร้อม checksum การสำรอง การซ้อมกู้คืน งบเวลา transaction และ lock วิธีตรวจผล และวิธีย้อนกลับ

คู่มือเชื่อมต่อเฉพาะเครื่อง สคริปต์ที่ระบุปลายทางจริง รายงานภายใน และคีย์อยู่ภายนอก Git
