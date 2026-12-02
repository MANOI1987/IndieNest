# IndieNest

แอป Community สำหรับค้นหา แบ่งปัน และรีวิวเกม Indie จาก itch.io
โปรเจ็กต์วิชา CSC361 B02 Programming for Digital Innovation 2

**ปัญหาที่ต้องการแก้:** Community ของ itch.io ใหญ่และมีเม็ดเงินมาก แต่ยังไม่มีพื้นที่ให้แสดงความคิดเห็นได้มากเท่าเกมกระแสหลัก

## 🔑 บัญชีสำหรับ Login (ทดสอบ)

กด Run ใน Xcode แล้วใช้บัญชีเหล่านี้ล็อกอินได้เลย **รหัสผ่านทุกบัญชีคือ `test1234`**
พิมพ์ได้ทั้ง **Username** หรือ **Email** ในช่องแรก

| Username | Email | Password | บทบาท | ใช้ทดสอบอะไร |
|---|---|---|---|---|
| `player1` | player1@test.com | `test1234` | Player | มีรีวิว 3 เกม และบุ๊กมาร์ก 2 เกม (Horror, Puzzle) |
| `player2` | player2@test.com | `test1234` | Player | มีรีวิว 2 เกม และบุ๊กมาร์ก 1 เกม (Action) |
| `player3` | player3@test.com | `test1234` | Player | ไม่มีบุ๊กมาร์ก (ใช้ทดสอบหน้า Bookmarks ว่าง) |
| `player4` | player4@test.com | `test1234` | Player | ผู้เล่นทั่วไป |
| `player5` | player5@test.com | `test1234` | Player | ผู้เล่นทั่วไป |
| `player6` | player6@test.com | `test1234` | Player | ผู้เล่นทั่วไป |
| `dev1` | dev1@test.com | `test1234` | Developer | เจ้าของเกม Horror Game, Puzzle Game |
| `dev2` | dev2@test.com | `test1234` | Developer | เจ้าของเกม Adventure, Action, Other Game |

> ⚠️ เป็นบัญชีทดสอบในไฟล์ `test.db` เท่านั้น ไม่ใช่บัญชีจริง
> รหัสผ่านในฐานข้อมูลเก็บเป็น **SHA-256 hash** (ไม่เก็บรหัสจริง) แอปแปลงรหัสที่พิมพ์เป็น hash ก่อนเทียบ

**ลองสมัครบัญชีใหม่:** หน้า Login → กด "ยังไม่มีบัญชี? สมัครสมาชิก" → กรอกข้อมูล → เลือก Player หรือ Developer

## ระบบ Login ทำงานยังไง (Issue #2)

| ไฟล์ | หน้าที่ |
|---|---|
| `IndieNest/IndieNestApp.swift` | จุดเริ่มแอป: ยังไม่ล็อกอิน → หน้า Login, ล็อกอินแล้ว → หน้าหลัก |
| `IndieNest/Auth/AuthManager.swift` | จำว่าใครล็อกอินอยู่ + ทำ Login / Register / Logout |
| `IndieNest/Auth/LoginView.swift` | หน้าเข้าสู่ระบบ |
| `IndieNest/Auth/RegisterView.swift` | หน้าสมัครสมาชิก (เลือก Player / Developer) |
| `IndieNestTests/AuthManagerTests.swift` | เทสระบบ Login 7 ข้อ |

```
เปิดแอป → AuthManager ดูว่าเคยล็อกอินค้างไว้ไหม (จำ user_id ไว้ใน UserDefaults)
            ├─ ไม่เคย → หน้า Login
            └─ เคย    → หน้าหลักเลย ไม่ต้องล็อกอินใหม่

กด "เข้าสู่ระบบ" → AuthManager.login() → DatabaseManager.login() ค้นในตาราง users
            ├─ เจอ   → จำ user ไว้ → แอปสลับไปหน้าหลักเอง (@Observable)
            └─ ไม่เจอ → ขึ้นข้อความสีแดง "ชื่อผู้ใช้หรือรหัสผ่านไม่ถูกต้อง"

กด "ออกจากระบบ" → AuthManager.logout() → ลืม user → กลับหน้า Login
```

ทุกบรรทัดในไฟล์ `Auth/` และ `IndieNestApp.swift` มีคอมเมนต์ภาษาไทยอธิบายไว้ในโค้ด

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

บัญชีทดสอบใน `test.db` ดูได้ที่หัวข้อ [🔑 บัญชีสำหรับ Login](#-บัญชีสำหรับ-login-ทดสอบ) ด้านบน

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
