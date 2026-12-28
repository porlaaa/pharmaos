# แท็บและสิทธิ์ตาม Web

สร้างจาก frontend/src/registry.ts ด้วย npm run matrix ใน mobile รายการนี้แสดงการผูกฟอร์มและ API ในโค้ด ผลทดสอบแยกไว้ใน [รายงาน](MOBILE-PARITY-TH.md) สิทธิ์ของหน้าหลักยังต้องผ่านด้วย เครื่องหมาย — หมายถึงไม่มีฟอร์มเพิ่มทั่วไปในแท็บนั้น ปุ่มตามแถวหรือตามสถานะเอกสารอาจยังมีอยู่

## โมดูลจาก navigation.ts

| Route | โมดูล | สิทธิ์หน้าหลัก | จำนวนแท็บ |
|---|---|---|---:|
| / | ภาพรวม | read | 0 |
| /sales | ประวัติการขาย | pos | 4 |
| /products | สินค้าและยา | read | 14 |
| /inventory | คลังสินค้า | inventory | 13 |
| /purchases | จัดซื้อ | purchase | 6 |
| /wholesale | ขายส่ง | wholesale | 8 |
| /customers | ลูกค้า | customers | 3 |
| /finance | การเงิน | finance | 5 |
| /reports | รายงาน | report | 23 |
| /admin | พนักงานและสิทธิ์ | admin | 8 |
| /settings | ตั้งค่าระบบ | admin | 5 |

รวม 11 โมดูล, 89 แท็บ (Dashboard เป็นหน้าเดี่ยว) ไม่รวม Retail POS

## แท็บและการผูก API

| หน้า | แท็บ | สิทธิ์อ่าน | GET | POST จากปุ่มเพิ่ม | สิทธิ์เพิ่ม |
|---|---|---|---|---|---|
| การเงิน | เจ้าหนี้ | finance | payables | — | — |
| การเงิน | ใบลดหนี้ผู้ขาย | finance | payables/credits | — | — |
| การเงิน | ชำระผู้ขาย | finance | payables/payments | — | — |
| การเงิน | รายรับรายจ่าย | finance | finance/entries | finance/entries | finance |
| การเงิน | ผลประกอบการ | finance | reports/operations | — | — |
| สินค้าและยา | รายการสินค้า | read | products | products | catalog |
| สินค้าและยา | หมวดหมู่ | catalog | categories | categories | catalog |
| สินค้าและยา | หน่วย | catalog | units | units | catalog |
| สินค้าและยา | บาร์โค้ด | catalog | barcodes | barcodes | catalog |
| สินค้าและยา | ชุดราคา | catalog | price-lists | price-lists | catalog |
| สินค้าและยา | ราคาขาย | catalog | prices | prices | catalog |
| สินค้าและยา | ข้อมูลยา | pharmacy | medicine | medicine | pharmacy |
| สินค้าและยา | ประเภทยา | pharmacy | medicine/classes | medicine/classes | pharmacy |
| สินค้าและยา | รูปแบบยา | pharmacy | medicine/forms | medicine/forms | pharmacy |
| สินค้าและยา | สารสำคัญ | pharmacy | medicine/ingredients | medicine/ingredients | pharmacy |
| สินค้าและยา | ส่วนประกอบ | pharmacy | medicine/composition | medicine/composition | pharmacy |
| สินค้าและยา | ทะเบียนยา | pharmacy | medicine/registrations | medicine/registrations | pharmacy |
| สินค้าและยา | กฎการขาย | pharmacy | medicine/rules | medicine/rules | pharmacy |
| สินค้าและยา | บันทึกการจ่ายยา | pharmacy | medicine/sales | — | — |
| คลังสินค้า | ยอดคงเหลือ | read | inventory/balances | — | — |
| คลังสินค้า | ใบขอเบิก | inventory | inventory/requests | inventory/requests | inventory |
| คลังสินค้า | ผลตรวจนับ | inventory | inventory/counts | — | — |
| คลังสินค้า | ยากักแยก | inventory | inventory/quarantine | — | — |
| คลังสินค้า | ล็อตสินค้า | inventory | batches | batches | inventory |
| คลังสินค้า | การจอง | inventory | inventory/reservations | — | — |
| คลังสินค้า | โอนสินค้า | transfer + central | transfers | transfers | transfer |
| คลังสินค้า | สูญหายระหว่างโอน | transfer + central | transfers/losses | — | — |
| คลังสินค้า | คลัง | inventory | warehouses | warehouses | inventory |
| คลังสินค้า | จุดสั่งซื้อ | inventory | reorder | reorder | inventory |
| คลังสินค้า | ขายช้า 30 วัน | inventory | reports/slow | — | — |
| คลังสินค้า | สต็อกต่ำ | inventory | reports/low-stock | — | — |
| คลังสินค้า | วันหมดอายุ | inventory | reports/expiry | — | — |
| จัดซื้อ | ใบสั่งซื้อ | purchase | purchases | purchases | purchase |
| จัดซื้อ | ใบขอซื้อ | purchase | purchases/requests | purchases/requests | purchase |
| จัดซื้อ | ผู้จำหน่าย | purchase | suppliers | suppliers | purchase |
| จัดซื้อ | สินค้าผู้จำหน่าย | purchase | supplier-products | supplier-products | purchase |
| จัดซื้อ | ประวัติรับสินค้า | purchase | purchases/receipts | — | — |
| จัดซื้อ | เอกสารตรวจรับสินค้า | purchase | purchases/receipt-documents | — | — |
| ขายส่งและบัญชี | คำสั่งขายส่ง | wholesale | wholesale/orders | — | — |
| ขายส่งและบัญชี | ใบจัดสินค้า | wholesale | wholesale/picking | — | — |
| ขายส่งและบัญชี | ประวัติส่งของ | wholesale | wholesale/deliveries | — | — |
| ขายส่งและบัญชี | วงเงิน | credit | credit-limits | credit-limits | credit |
| ขายส่งและบัญชี | ลูกหนี้ | report | reports/receivables | — | — |
| ขายส่งและบัญชี | อายุลูกหนี้ | report | reports/aging | — | — |
| ขายส่งและบัญชี | ใบแจ้งหนี้ | pos | invoices | — | — |
| ขายส่งและบัญชี | ใบลดหนี้ | returns | credit-notes | — | — |
| ลูกค้า | ลูกค้า | customers | customers | customers | customers |
| ลูกค้า | กลุ่มลูกค้า | customers | customer-groups | customer-groups | customers |
| ลูกค้า | ประวัติข้อมูลใบอนุญาตลูกค้า (ยังไม่รับรอง) | customers | company/customer-licenses | company/customer-licenses | customers |
| พนักงานและสิทธิ์ | พนักงาน | admin | admin/employees | — | — |
| พนักงานและสิทธิ์ | ผู้ใช้ | admin | admin/users | admin/users | admin |
| พนักงานและสิทธิ์ | บทบาท | admin | admin/roles | admin/roles | admin |
| พนักงานและสิทธิ์ | สิทธิ์ | admin | admin/permissions | admin/permissions | admin |
| พนักงานและสิทธิ์ | กำหนดบทบาท | admin | admin/user_roles | admin/assign-role | admin |
| พนักงานและสิทธิ์ | กำหนดสิทธิ์ | admin | admin/role_permissions | admin/grant | admin |
| พนักงานและสิทธิ์ | มอบหมายสาขา | admin | admin/employee_branch_assignments | admin/assign-branch | admin |
| พนักงานและสิทธิ์ | ประวัติกิจกรรม | admin | admin/audit_logs | — | — |
| ตั้งค่าระบบ | ข้อมูลนิติบุคคล | admin | company/profile | company/profile | admin |
| ตั้งค่าระบบ | ประวัติข้อมูลใบอนุญาตสาขา (ยังไม่รับรอง) | admin | company/branch-licenses | company/branch-licenses | admin |
| ตั้งค่าระบบ | สาขา | admin | admin/branches | admin/branches | admin |
| ตั้งค่าระบบ | ตั้งค่าแจ้งเตือน | admin | admin/settings | admin/settings | admin |
| ตั้งค่าระบบ | เครื่องขาย | pos | cash/registers | cash/registers | pos |
| ประวัติการขาย | ประวัติบิล | pos | pos/sales | — | — |
| ประวัติการขาย | ประวัติปิดกะ | pos | cash/history | — | — |
| ประวัติการขาย | กะเงินสด | pos | cash/sessions | cash/open | pos |
| ประวัติการขาย | เครื่องขาย | pos | cash/registers | cash/registers | pos |
| รายงาน | รายวัน | report | reports/daily | — | — |
| รายงาน | รายเดือน | report | reports/monthly | — | — |
| รายงาน | สาขา | report | reports/branch | — | — |
| รายงาน | สินค้า | report | reports/product | — | — |
| รายงาน | กำไรขั้นต้น | report | reports/profit | — | — |
| รายงาน | มูลค่าคลัง | report | reports/valuation | — | — |
| รายงาน | หมดอายุ | inventory | reports/expiry | — | — |
| รายงาน | สต็อกต่ำ | inventory | reports/low-stock | — | — |
| รายงาน | จัดซื้อ | report | reports/purchases | — | — |
| รายงาน | พนักงานขาย | report | reports/cashiers | — | — |
| รายงาน | ลูกค้า | report | reports/customers | — | — |
| รายงาน | ขายส่ง | report | reports/wholesale | — | — |
| รายงาน | ลูกหนี้ | report | reports/receivables | — | — |
| รายงาน | รับเงินสุทธิ | report | reports/settlements | — | — |
| รายงาน | ขย.9 | report | reports/khay9 | — | — |
| รายงาน | ภาษีรวมในราคา | report | reports/tax | — | — |
| รายงาน | ยอดรายชั่วโมง | report | reports/hourly | — | — |
| รายงาน | กำไรรายสินค้า | report | reports/margin | — | — |
| รายงาน | เทียบสาขา | report + central | reports/overview | — | — |
| รายงาน | ติดตามเรียกคืน | pharmacy | reports/recalls | — | — |
| รายงาน | ขย.10 · ร่าง | pharmacy | reports/khay10 | — | — |
| รายงาน | ขย.11 · ร่าง | pharmacy | reports/khay11 | — | — |
| รายงาน | ขย.13 · ร่าง | pharmacy | reports/khay13 | — | — |
