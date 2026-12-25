# การทำงานกับ Git ทั้ง 6 repo

[pharmaos](https://github.com/porlaaa/pharmaos) เก็บคู่มือ สคริปต์เปิดเดโม และ commit ของแต่ละส่วนที่ทดสอบร่วมกันแล้ว แต่ละ repo มี main และกำหนดสิทธิ์แยกกันได้ การอนุญาตให้อ่าน repo หลักไม่ได้ให้สิทธิ์อ่าน submodules โดยอัตโนมัติ ประวัติเดิมของ repo หลักยังมีโค้ดก่อนแยก จึงควรจำกัดสิทธิ์อ่านประวัติด้วย

| Repo | โฟลเดอร์เมื่อ clone ชุดรวม | สิ่งที่ตรวจแยกได้ |
| --- | --- | --- |
| [pharmaos-frontend](https://github.com/porlaaa/pharmaos-frontend) | frontend | lint, typecheck, unit tests, build |
| [pharmaos-mobile](https://github.com/porlaaa/pharmaos-mobile) | mobile | Expo และ React Native ต้องใช้ frontend และ backend ในชุดรวม |
| [pharmaos-backend](https://github.com/porlaaa/pharmaos-backend) | backend | lint, typecheck, build, สร้าง API spec |
| [pharmaos-database](https://github.com/porlaaa/pharmaos-database) | database | สร้าง SQL และทดสอบบน Windows PostgreSQL จำลอง |
| [pharmaos-infrastructure](https://github.com/porlaaa/pharmaos-infrastructure) | infrastructure | ตรวจการตั้งค่า Compose และ Nginx ในบริบทของชุดรวม |

## เปิดชุดที่ตรงกัน

```powershell
git clone --recurse-submodules https://github.com/porlaaa/pharmaos.git
Set-Location pharmaos
git submodule status
.\start-local.ps1
```

หากเพิ่ง clone โดยลืม submodules ใช้ `git submodule update --init --recursive` หากมีสำเนาก่อนแยก repo ให้ clone ลงโฟลเดอร์ใหม่เพื่อรักษาไฟล์เฉพาะเครื่องในสำเนาเดิม

## เริ่มงาน Mobile

หลัง clone ชุดรวม รันจากรากโปรเจกต์ด้วย Node 22.18

```powershell
npm --prefix frontend ci
npm --prefix mobile ci
npm --prefix mobile run typecheck
git -C mobile switch -c feature/mobile-search
```

ดู [คู่มือ Mobile](https://github.com/porlaaa/pharmaos-mobile/blob/main/README.md) สำหรับการเปิดแอปและทดสอบกับ API แยก branch ของแต่ละงานใน repo ที่แก้ แล้วเปิด Pull Request เข้า main ของ repo นั้น เมื่อรวมงานแล้วให้อัปเดต commit ของ submodule ใน repo หลักผ่าน Pull Request อีกครั้ง

## อัปเดตและส่งงาน

1. ตรวจ `git status` ที่รากและในส่วนที่จะเปลี่ยน เก็บงานที่ค้างให้เรียบร้อยก่อนอัปเดต ใช้ `git pull --ff-only` ที่ราก ตามด้วย `git submodule update --init --recursive` เพื่อรับชุดที่ทีมเลือก
2. Submodule อาจอยู่ในสถานะ detached HEAD ให้สร้าง branch เช่น `git -C frontend switch -c codex/pos-search` แล้ว commit และ push ใน frontend เปิด PR ของส่วนที่แก้
3. หลังรวม PR แล้ว ใช้ `git -C frontend fetch origin` และ `git -C frontend switch --detach origin/main` จากราก จากนั้น [ทดสอบทั้งชุด](../README.md) รวมถึง Playwright ถ้าเกี่ยวข้องกับหน้าเว็บ
4. สร้าง branch ใน repo หลักแล้วใช้ `git add frontend` และ commit เพื่อบันทึก commit ใหม่ ส่ง PR ของชุดรวมแยกต่างหาก เปลี่ยนชื่อโฟลเดอร์ตามส่วนที่แก้
5. หากต้องการกลับไปชุดก่อนหน้า ให้ตรวจความเข้ากันได้ของ API และ schema ก่อน เลือก commit ของ repo หลักที่ผ่านการทดสอบ แล้วอัปเดต submodules ตาม commit นั้น การเปลี่ยน Git ไม่ย้อนข้อมูลหรือ migration บนฐานจริง

## การทดสอบข้าม repo

Backend integration tests อ่าน schema, seed และ SQL ตรวจสอบจาก database ในโฟลเดอร์ข้างกัน ส่วน Playwright เรียก dev.cjs จากราก จึงต้องใช้ชุดรวม เรียก `.\verify-local.ps1` ในสำเนาทดสอบใหม่บน Windows มี Node 22.18 และ Chromium ของ Playwright ติดตั้งไว้แล้ว สคริปต์ใช้ npm ci ซึ่งติดตั้ง dependencies ใหม่และสร้างเอกสารจากฐานจำลอง ให้ตรวจ git status หลังรัน

GitHub Actions ของเว็บ API และฐานข้อมูลทำงานเมื่อเปิด PR เข้า main หรือสั่งด้วยตนเอง ใช้สิทธิ์อ่านเฉพาะ repo นั้น การทดสอบข้าม repo ทำในเครื่องด้วยชุดรวม ไม่มีการ deploy อัตโนมัติ
