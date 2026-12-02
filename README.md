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
หลังแก้ `schema.sql`, `seed.sql` หรือ `test_data.sql` ให้รันคำสั่งนี้ สคริปต์จะสร้าง `.db` ใหม่ทั้งสองไฟล์ และคัดลอกเข้าแอปที่ `IndieNest/Database/` ให้ด้วย
```bash
sh database/sqlite/build.sh
```

## ใช้ฐานข้อมูลในแอป (Swift + GRDB)

| ไฟล์ | หน้าที่ |
|---|---|
| `IndieNest/Database/DatabaseManager.swift` | ฟังก์ชันทั้งหมดที่หน้าจอเรียกใช้ |
| `IndieNest/Models/` | `User`, `Game`, `GameSummary`, `Review`, `Bookmark` |
| `IndieNest/Database/DatabaseTestView.swift` | หน้าจอทดสอบ ดูข้อมูลจริงจากฐานข้อมูลใน Canvas |
| `IndieNestTests/DatabaseManagerTests.swift` | เทสของฐานข้อมูล (กด ⌘U ใน Xcode) |

```swift
let games = try DatabaseManager.shared.fetchLatestGames()
let user  = try DatabaseManager.shared.login(usernameOrEmail: "player1", password: "test1234")
```

- ตอนนี้แอปใช้ **`test.db`** ถ้าจะใช้ฐานข้อมูลจริงให้แก้ `fileName` ใน `DatabaseManager.swift` เป็น `"indienest.db"`
- อยากดูว่าฐานข้อมูลทำงานไหม ให้เปิด `IndieNest/Database/DatabaseTestView.swift` แล้วดูที่ Canvas ด้านขวา
- เปิดแอปครั้งแรก ไฟล์จะถูกคัดลอกไปไว้ในเครื่องจำลอง ถ้าแก้ `.db` แล้วอยากเห็นข้อมูลใหม่ ให้ลบแอปออกจาก Simulator แล้วกด Run ใหม่
