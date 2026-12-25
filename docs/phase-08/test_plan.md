# Phase 8 • แผนทดสอบและวิธีทำซ้ำ

ใช้ข้อมูลจำลอง แยกฐานข้อมูลทดสอบจากการใช้งานจริง รัน Android บน AVD สำหรับทดสอบโดยเฉพาะ รุ่น debug ใช้ package ID เดียวกับแอปหลัก

| ขั้น | วิธีตรวจ | หลักฐาน |
|---|---|---|
| 8.1 | เทียบเอกสาร Phase 1, 2, 4–5 กับเส้นทางหลัก | [ตารางข้อกำหนด](requirements_traceability.md) |
| 8.2 | คำนวณผลคาดหมายแยกจากโค้ดจริง | [สูตรและกรณีทดสอบ](test_cases.md) |
| 8.3 | เปิดฐานข้อมูลเก่า ตรวจแถวเดิมและ foreign keys | [Migration](../../test/core/database/database_migration_test.dart) |
| 8.4–8.6 | ทดสอบฟีเจอร์ เส้นทางข้ามหน้า และขนาดหน้าจอ | [ข้อบกพร่องและการทดสอบซ้ำ](bug_tracker.md) |
| 8.7–8.8 | ทดสอบไฟล์จริง ข้อมูลเสีย และประวัติ 60 เดือน | [ผลบน Android](performance_report.md) |
| 8.9 | ทดลองใช้งานและยืนยันความเหมาะสม | [แบบตรวจรับ](uat_checklist.md) |
| 8.10 | รันซ้ำทั้งชุดหลังแก้ไขและตรวจรายการค้าง | [สรุป](final_verification.md) |
| 8.11 | Dashboard ปฏิทิน และบันทึกรายจ่ายบนจอเล็กและใหญ่ | [ทดสอบการบันทึกและแก้ไข](../../test/features/expense/responsive_record_test.dart) |

## คำสั่ง

```sh
dart analyze
flutter test --reporter expanded
flutter devices
flutter test integration_test -d emulator-5554 --reporter expanded
flutter test integration_test -d emulator-5554 --dart-define=TEST_DOCUMENT_PICKER=true --reporter expanded
flutter build apk --debug -t lib/main.dart
```

เปลี่ยนหมายเลขอุปกรณ์ตามผล flutter devices สำหรับชุดปกติให้ทดลองเปิดโหมดเครื่องบินบน AVD แล้วคืนค่าหลังทดสอบ ชุดที่เปิด TEST_DOCUMENT_PICKER ให้ยกเลิกครั้งแรก บันทึกไฟล์ SF8 ใน Downloads แล้วเลือกไฟล์เดียวกันเมื่อหน้าต่างระบบเปิดขึ้นอีกครั้ง โปรแกรมตรวจค่าภายในไฟล์หลัง restore เอง

เกณฑ์การปิดงานคือเทสต์ผ่าน ไม่มีบั๊กข้อมูลหายหรือคำนวณผิดที่ทราบอยู่ และผู้ใช้ตรวจรับแล้ว หากพบปัญหาให้เก็บขั้นตอนทำซ้ำ เพิ่มเคสที่แสดงปัญหา แก้ไข แล้วรันชุดรวมก่อนตรวจรับอีกครั้ง
