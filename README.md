# PharmaOS

ระบบร้านยาภาษาไทยสำหรับขายปลีกและขายส่งหลายสาขา ครอบคลุมจุดขาย การจัดซื้อ คลังกลาง การโอนสินค้าระหว่างสาขา และการเงิน ติดตามสินค้าตามล็อตและวันหมดอายุ

**สถานะ** ใช้ทดลองด้วยข้อมูลจำลองในเครื่อง Windows x64 ดู [ฟังก์ชันที่ทดสอบแล้วและงานที่เหลือ](docs/foundation-checklist.md) ก่อนประเมินการใช้งานจริง ยังไม่ได้ยืนยันความพร้อมของระบบจริงหรือการปฏิบัติตามข้อกำกับ

[คู่มือผู้ใช้ PDF](docs/PharmaOS-Customer-Guide-TH.pdf) · [ภาพรวม PDF](docs/PharmaOS-Overview-TH.pdf) · [สารบัญเอกสาร](docs/README.md)

## เปิดเดโมครั้งแรก

ติดตั้ง Git, Node.js 22.18 พร้อม npm และใช้ PowerShell บน Windows x64 บัญชี GitHub ต้องมีสิทธิ์อ่าน repository นี้

```powershell
git clone https://github.com/porlaaa/pharmaos.git
Set-Location pharmaos
.\start-local.ps1
```

1. สคริปต์ติดตั้งแพ็กเกจที่ยังไม่มีและ build API ครั้งแรกต้องใช้อินเทอร์เน็ต กำหนดรหัสเดโมใหม่อย่างน้อย 12 ตัวอักษร ไม่เกิน 72 ไบต์ UTF-8
2. เปิด [หน้าร้าน](http://127.0.0.1:5173) ใช้รหัสองค์กรที่กรอกไว้ให้ ชื่อผู้ใช้ `demo-1` และรหัสที่เพิ่งกำหนด ตรวจสาขาก่อนเริ่มทำรายการ
3. เปิด [Swagger](http://127.0.0.1:3000/docs) เพื่อดู API หรือ [ตรวจสถานะ](http://127.0.0.1:5173/api/v1/health/ready) หากหน้าเว็บเรียกข้อมูลไม่ได้
4. กด Ctrl+C ในหน้าต่างที่เปิดเดโมเพื่อหยุด เมื่อเริ่มโปรเซสใหม่ระบบสร้างฐานข้อมูลใหม่ หากเดโมเดิมยังทำงานอยู่ให้ใช้รหัสเดิม

ใช้ข้อมูลจำลองเท่านั้น เดโมใช้ PostgreSQL แยกในเครื่อง ไม่ต้องตั้งค่า AWS หรือเชื่อมฐานข้อมูลของร้าน หากพอร์ต 3000 หรือ 5173 ถูกใช้งาน ให้ตรวจโปรแกรมที่เปิดพอร์ตอยู่ก่อน

## โครงสร้างโปรเจกต์

| โฟลเดอร์ | หน้าที่ | เครื่องมือหลัก |
| --- | --- | --- |
| [frontend](frontend/README.md) | หน้าร้าน POS สแกนบาร์โค้ด แดชบอร์ดและงานหลังร้าน | React, TypeScript, Vite |
| [backend](backend/README.md) | ตรวจสิทธิ์ คำนวณราคา บันทึกธุรกรรมและให้บริการ API | NestJS, Zod, pg |
| [database](database/README.md) | แบบจำลองข้อมูล SQL ฟังก์ชัน ทริกเกอร์และการทดสอบ | PostgreSQL, Python |
| [docs](docs/README.md) | คู่มือผู้ใช้ สถาปัตยกรรม API และ ERD | Markdown, Mermaid, PDF |

เก็บทั้งสามส่วนใน repo เดียวเพื่อให้ API และ schema ตรงรุ่นกัน แต่ละส่วนมีชุดคำสั่งของตัวเอง `dev.cjs` เชื่อมเว็บกับ API ผ่าน `/api` และเรียกสคริปต์สร้างฐานจำลอง ส่วน `package.json` ที่รากใช้ทดสอบฐานข้อมูล

## ตรวจงานก่อนส่ง

รันจากรากโปรเจกต์ ใช้ Python 3.11 ขึ้นไปเมื่อต้องสร้าง SQL ใหม่ คำสั่งทดสอบฐานข้อมูลอาจสร้างเอกสารจาก catalog ในเครื่อง ควรตรวจ diff หลังรัน

```powershell
npm.cmd ci --ignore-scripts
npm.cmd test
npm.cmd --prefix backend ci --ignore-scripts
npm.cmd --prefix backend run lint
npm.cmd --prefix backend run typecheck
npm.cmd --prefix backend test
npm.cmd --prefix backend run spec
npm.cmd --prefix frontend ci --ignore-scripts
npm.cmd --prefix frontend run lint
npm.cmd --prefix frontend run typecheck
npm.cmd --prefix frontend test
npm.cmd --prefix frontend run build
```

ดู [ทดสอบผ่านเบราว์เซอร์](frontend/README.md) และ [ข้อกำหนดการพัฒนา](AGENTS.md) ห้ามนำคีย์ ไฟล์เชื่อมต่อ รายงานภายใน ข้อมูลลูกค้า หรือสำเนาฐานข้อมูลเข้า Git ห้ามรัน bootstrap หรือ seed บนฐานที่ใช้ร่วมกันหรือ RDS
