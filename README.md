# IndieNest

แอป Community สำหรับค้นหา แบ่งปัน และรีวิวเกม Indie จาก itch.io
โปรเจ็กต์วิชา CSC361 B02 Programming for Digital Innovation 2

**ปัญหาที่ต้องการแก้:** Community ของ itch.io ใหญ่และมีเม็ดเงินมาก แต่ยังไม่มีพื้นที่ให้แสดงความคิดเห็นได้มากเท่าเกมกระแสหลัก

## ฐานข้อมูล (SQLite)

| ไฟล์ | ใช้ทำอะไร |
|---|---|
| `database/ER_Diagram.md` | ER Diagram และคำอธิบายตาราง |
| `database/sqlite/schema.sql` | สร้างตารางทั้งหมด (users, games, reviews, bookmarks) |
| `database/sqlite/indienest.db` | ฐานข้อมูลหลักของแอป |
| `database/sqlite/test.db` | ฐานข้อมูลสำหรับทดสอบ (มีข้อมูลครบทุกกรณี) |
| `database/sqlite/test_data.sql` | ข้อมูลที่ใส่ใน `test.db` |
| `database/sqlite/seed.sql` | ข้อมูลตัวอย่างที่ใส่ใน `indienest.db` |
| `database/sqlite/queries.sql` | Query ตัวอย่างของแต่ละหน้าในแอป |

### บัญชีทดสอบใน `test.db`
รหัสผ่านทุกบัญชีคือ `test1234` (เป็นค่าทดสอบเท่านั้น)

| username | role |
|---|---|
| `player1` – `player6` | player |
| `dev1`, `dev2` | developer |

### สร้างฐานข้อมูลใหม่จาก SQL
```bash
cd database/sqlite
rm -f test.db && sqlite3 test.db < schema.sql && sqlite3 test.db < test_data.sql
rm -f indienest.db && sqlite3 indienest.db < schema.sql && sqlite3 indienest.db < seed.sql
```
