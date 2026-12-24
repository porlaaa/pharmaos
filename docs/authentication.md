# การเข้าสู่ระบบและสิทธิ์

เริ่ม demo ในเครื่องแล้วใช้ POST /api/v1/auth/login ส่ง org_id, subject และ password ใน JSON เท่านั้น ใช้ subject demo-1 และรหัสที่สร้างสำหรับ demo ความยาวอย่างน้อย 12 ตัว และไม่เกิน 72 bytes ของ UTF-8 ระบบเก็บ bcrypt cost 12 ใน api_passwords

Access token แบบ HS256 มีอายุ 15 นาที ตรวจ issuer, audience, session และสถานะบัญชีทุกครั้ง Refresh token สุ่ม 48 bytes เก็บ SHA-256 เท่านั้น ใช้ POST auth/refresh พร้อม org_id, refresh_token ใน body ภายใน 7 วัน เมื่อสำเร็จแทนที่ token ทั้งคู่และเพิกถอน session เดิม POST auth/logout พร้อม {} และ Bearer จะออกจากทุกอุปกรณ์ เก็บ refresh ใน secure storage ฝั่ง client ห้ามใส่ใน URL เอกสารหรือ log เว็บจริงควรออกแบบ BFF หรือ HttpOnly cookie และ CSRF ก่อนเผยแพร่

GET auth/me ส่ง branch assignments ใช้ X-Branch-Id ที่ผู้ใช้ได้รับมอบหมายสำหรับคำขอธุรกิจ การตรวจอาศัย employee_branch_assignments, user_roles และ role_permissions บทบาท administrator เป็นสิทธิ์ครบเฉพาะองค์กรโดยยังต้องมีสาขา สิทธิ์ central เปิดมุมมองหลายคลังเฉพาะงาน inventory, purchase, transfer และ approve การขายและรายงานปกติจำกัดสาขาที่เลือก

สร้างพนักงานและบัญชีในคำขอเดียวผ่าน POST admin/users กำหนด role และสาขาแรก เพิ่มสาขาและบทบาทด้วย admin/assign-branch และ admin/assign-role ใช้ admin/disable เมื่อออกจากงาน ผู้ที่มี admin อาจเพิ่มสิทธิ์สำคัญได้ จึงจำกัดให้ผู้ดูแลที่เชื่อถือได้เท่านั้น role seed ส่วนใหญ่มีเพียงสิทธิ์พื้นฐาน ต้องจัด grant เพิ่มตามหน้าที่ ดู scope ใน [ตาราง API](https://github.com/porlaaa/pharmaos-backend/blob/main/docs/api-reference.md)

ยังไม่มี MFA, self-service password reset, การถอดสิทธิ์แบบละเอียด และการบังคับยกเลิกทั้ง token family เมื่อพบ reuse ต้องวางมาตรการก่อน production
