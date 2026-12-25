# Phase 8.1–8.6 • การตรวจข้อกำหนดและหลักฐาน

อ้างอิง [Requirement V3](../phase-01/SpendFlow_Requirement_V3.html), [User Stories และ Business Rules](../phase-02/SpendFlow_Phase2_Design.html) และ [System Design / UI](../phase-04-05/SpendFlow_Phase4_5_Design.html) เทียบกับโค้ดบนฐาน b3e6580 และการแก้ไข Phase 8 ตารางนี้เชื่อมโยงตามกลุ่มฟีเจอร์ การผ่านชุดทดสอบยังไม่ได้รับรอง Acceptance Criteria ทั้ง 124 ข้อเป็นรายข้อ

| ฟีเจอร์ | หลักฐานทดสอบ | พฤติกรรมสำคัญ |
|---|---|---|
| F01 • BR-01 | [Monthly plan](../../test/features/monthly_plan/) | แผนแยกเดือน ป้องกันซ้ำ คัดลอกเฉพาะการตั้งค่าและแผนประจำ ตรวจการยืนยันลบ |
| F02 • BR-02 | [Income](../../test/features/income/) | แยกยอดคาดการณ์ สะสม รับจริง รวมถึงรับต่างเดือน |
| F03 • BR-03 | [Calendar](../../test/features/calendar/) และ [AC-03-09](../../test/features/expense/daily_expense_flow_test.dart) | ประเภทวัน รายวันและรายสัปดาห์ บันทึกรายจ่ายตรงวันที่เลือก |
| F04 • BR-04 | [Expense planning](../../test/features/expense/expense_planner_test.dart) | ช่วงวันที่ เวอร์ชัน ผู้จ่ายตามประเภทวัน |
| F05 • BR-05 | [Expense tracking](../../test/features/expense/expense_tracking_repository_test.dart) | ยอดอัตโนมัติ ไม่สร้างซ้ำ ยอดศูนย์ต่างจากรอกรอก |
| F06 • BR-06 | [Budget](../../test/features/budget/) และ [ชุดข้ามฟีเจอร์](../../test/phase_8_test.dart) | ทดสอบศูนย์ ค่าติดลบ และระดับสตางค์ |
| F07 • BR-07 | [Family](../../test/features/family/family_repository_test.dart) | โหมดตามวันที่ ห้ามชำระเกิน แก้ยอดย้อนหลังแล้วเก็บประวัติเงินคืน |
| F08 • AC-08 | [Dashboard](../../test/features/dashboard/) และ [Android](../../integration_test/app_foundation_test.dart) | แผน 294 และนอกแผน 25 จากรายรับ 1,000 เหลือ 681 |
| F09 • BR-08 | [Reports](../../test/features/reports/) และ [หน้าจอหลัก](../../test/features/feature_screens_test.dart) | รายงานข้ามเดือน ไม่สร้างยอดจริง และสัปดาห์ตามการตั้งค่า |
| F10 • BR-08 | [Settings](../../test/features/settings/) และ [SQLite](../../test/core/database/) | ค่าตั้งต้น สำรอง ตรวจไฟล์ กู้คืนและล้างข้อมูล |

## ข้อแตกต่างจากแบบที่ต้องรับทราบ

- US-01-02 กล่าวถึงการคัดลอกอัตโนมัติ แอปใช้ปุ่มคัดลอกที่ยกเลิกได้ก่อนบันทึก การทดสอบยืนยันการคัดลอกเมื่อเลือกเท่านั้น ควรยืนยันความต้องการใน UAT ก่อนเปลี่ยนพฤติกรรมที่สร้างรายการทั้งเดือน
- การเลือกไฟล์ใช้ Android Storage Access Framework ผ่าน MethodChannel ส่วนการกู้คืนใช้ฐานข้อมูลพักและ transaction บนฐานข้อมูลปัจจุบัน แผนทดสอบจึงครอบคลุมทั้งหน้าต่างระบบและการ rollback
- ชุดหน้าจอที่ขยายข้อความตรวจเส้นทางหลักด้วยข้อมูลจำลอง การอ่านยอดยาวและการพิมพ์ด้วยแป้นพิมพ์จริงอยู่ใน [UAT](uat_checklist.md)
