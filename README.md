<p align="center">
  <img src="assets/icons/morning_river.png" width="84" height="84" alt="ไอคอน SpendFlow สายน้ำยามเช้า">
</p>

<h1 align="center">SpendFlow</h1>

<p align="center">
  <strong>Manage your spending, your way.</strong><br>
  วางแผนรายเดือน จดรายจ่าย ดูเงินที่เหลือใช้
</p>

<p align="center">
  <a href="https://github.com/krittapatj/spendflow/releases/latest"><strong>Download</strong></a> ·
  <a href="docs/installation.md">วิธีติดตั้ง</a> ·
  <a href="CHANGELOG.md">Changelog</a><br>
  <a href="docs/screenshots/README.md">ภาพหน้าจอ</a> ·
  <a href="docs/user-guide.md">วิธีใช้งาน</a> ·
  <a href="docs/backup-restore.md">สำรองข้อมูล</a>
</p>

<p align="center">
  <a href="docs/screenshots/dashboard.png"><img src="docs/screenshots/dashboard.png" width="30%" alt="หน้าหลัก แสดงเงินใช้จ่ายอิสระ 7,174.75 บาท"></a> &nbsp; <a href="docs/screenshots/calendar.png"><img src="docs/screenshots/calendar.png" width="30%" alt="ปฏิทิน แสดงวันที่บันทึกแล้วและวันที่รอบันทึก"></a> &nbsp; <a href="docs/screenshots/expense.png"><img src="docs/screenshots/expense.png" width="30%" alt="บันทึกรายจ่าย 75.25 บาท จากงบ 100 บาท"></a>
</p>

<p align="center">
  <sub>Android 7.0+ · ภาษาไทย · ออฟไลน์ · ไม่ต้องสมัครบัญชี</sub>
</p>

## ดาวน์โหลดและเริ่มใช้งาน

1. เปิด [Release ล่าสุด](https://github.com/krittapatj/spendflow/releases/latest) บนมือถือ แล้วเลือกไฟล์ `.apk` ของ SpendFlow ใน **Assets**
2. เปิดไฟล์เพื่อติดตั้ง หากมี SpendFlow อยู่แล้ว ให้ [สำรองข้อมูล](docs/backup-restore.md) ก่อนอัปเดต
3. เปิดแอป แตะ **ไปที่แผนรายเดือน** สร้างแผนแรก แล้วเพิ่มรายรับและงบรายวัน

[เริ่มใช้เดือนแรกพร้อมตัวอย่าง](docs/user-guide.md) · [ดูทุกรุ่น](https://github.com/krittapatj/spendflow/releases)

## จ่ายไปแล้วเท่าไร ยังต้องกันเงินไว้อีกเท่าไร

สมมติว่าตั้งงบอาหารวันละ 100 บาท วันนี้จ่าย 75.25 บาท จะเหลืองบ 24.75 บาท ถ้าวันไหนไม่ได้ใช้เงิน ให้กด **ไม่ได้ใช้เงิน** เพื่อยืนยันยอดศูนย์ ส่วนวันที่รอบันทึก แอปจะกันงบไว้ก่อน

| หน้าจอ | สิ่งที่ทำได้ |
|---|---|
| หน้าหลัก | ดูเงินใช้จ่ายอิสระ ยอดที่จ่ายจริง เงินกันไว้ และรายการที่รอบันทึก |
| ปฏิทิน | เลือกวันที่ บันทึกย้อนหลัง และกำหนดประเภทวันทำงานหรือวันหยุด |
| รายการ | วางแผนรายรับและรายจ่าย บันทึกยอดรับจริง และติดตามเงินที่ต้องคืนครอบครัว |
| รายงาน | เปรียบเทียบแผนกับยอดจริงตามวัน สัปดาห์ เดือน หรือช่วงวันที่เลือก |
| ตั้งค่า | จัดการหมวดหมู่ ประเภทวัน วันเริ่มสัปดาห์ และไฟล์สำรอง |

## ข้อมูลอยู่ที่ไหน

SpendFlow เก็บข้อมูลไว้ในมือถือ ใช้งานได้โดยไม่เชื่อมต่อธนาคารหรือเซิร์ฟเวอร์ และไม่มีการซิงก์ข้ามเครื่องอัตโนมัติ

**ก่อนถอนแอป ล้างข้อมูล หรือเปลี่ยนเครื่อง** ให้ [สร้างไฟล์สำรองแบบเข้ารหัส](docs/backup-restore.md) เก็บสำเนาไว้นอกมือถือและเก็บรหัสผ่านแยกจากไฟล์

## สำหรับนักพัฒนา

พัฒนาด้วย Flutter, Dart, Riverpod และ SQLite ผ่าน Drift ดู [วิธีตั้งค่าโปรเจกต์ รันเทสต์ และโครงสร้างฐานข้อมูล](docs/development.md) หรืออ่าน [รายละเอียดการปกป้องข้อมูล](docs/phase-09/data_protection.md)

SpendFlow เป็นโครงการส่วนบุคคล ไลบรารีและ [ฟอนต์ Noto Sans Thai](assets/fonts/OFL.txt) มีเงื่อนไขการใช้งานตามสัญญาอนุญาตของแต่ละรายการ
