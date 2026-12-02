# IndieNest (MVP) – ER Diagram

แอป Community สำหรับค้นหาและรีวิวเกม Indie บน itch.io
ฉบับย่อสำหรับ MVP: มี **4 ตาราง** ใช้งานได้ครบทุกหน้าใน Sitemap

**ฐานข้อมูลที่ใช้: SQLite** (เหมาะกับแอป iOS ที่เขียนด้วย Swift + GRDB)

| ไฟล์ | ใช้ทำอะไร |
|---|---|
| `sqlite/indienest.db` | ไฟล์ฐานข้อมูลจริง (ใส่ในโปรเจ็กต์ Xcode ได้เลย) |
| `sqlite/schema.sql` | สร้างตารางใหม่ทั้งหมด |
| `sqlite/seed.sql` | ใส่ข้อมูลตัวอย่าง |
| `sqlite/queries.sql` | Query ตัวอย่างของแต่ละหน้า |
| `mysql_old/` | สคริปต์ MySQL เวอร์ชันเก่า (เก็บไว้อ้างอิง ไม่ได้ใช้แล้ว) |

```mermaid
erDiagram
    users ||--o{ games     : "โพสต์ (developer)"
    users ||--o{ reviews   : "เขียน"
    games ||--o{ reviews   : "ได้รับ"
    users ||--o{ bookmarks : "บันทึก"
    games ||--o{ bookmarks : "ถูกบันทึก"

    users {
        integer  user_id PK "รหัสผู้ใช้"
        text     username "ห้ามซ้ำ"
        text     email "ห้ามซ้ำ"
        text     password "เก็บเป็น hash"
        text     role "player / developer"
        text     created_at
    }
    games {
        integer  game_id PK "รหัสเกม"
        integer  user_id FK "ผู้โพสต์"
        text     title "ชื่อเกม"
        text     genre "Horror/Puzzle/Adventure/Action/Other"
        text     cover_url "รูปปก"
        text     itch_url "ลิงก์ itch.io"
        text     created_at
    }
    reviews {
        integer  review_id PK "รหัสรีวิว"
        integer  game_id FK "เกมที่รีวิว"
        integer  user_id FK "คนเขียน"
        integer  rating "ดาว 1-5"
        text     comment
        text     created_at
    }
    bookmarks {
        integer  bookmark_id PK "รหัสบุ๊กมาร์ก"
        integer  user_id FK "เจ้าของ"
        integer  game_id FK "เกมที่บันทึก"
        text     created_at
    }
```

## กติกาการตั้งชื่อ PK / FK

| แบบ | กติกา | ตัวอย่าง |
|---|---|---|
| PK | ชื่อตาราง (เอกพจน์) + `_id` | `users` → `user_id`, `games` → `game_id` |
| FK | ใช้ชื่อเดียวกับ PK ที่อ้างถึง | `games.user_id` → `users.user_id` |

เห็นชื่อคอลัมน์ก็รู้ทันทีว่าเชื่อมกับตารางไหน เวลา JOIN ก็เขียนง่าย เช่น `ON g.user_id = u.user_id`

## ความสัมพันธ์

| ความสัมพันธ์ | แบบ | ความหมาย |
|---|---|---|
| users → games | 1 : N | Developer 1 คนโพสต์ได้หลายเกม |
| users → reviews | 1 : N | ผู้ใช้ 1 คนเขียนได้หลายรีวิว (แต่ 1 เกมได้ 1 รีวิว) |
| games → reviews | 1 : N | เกม 1 เกมมีได้หลายรีวิว |
| users ↔ games (ผ่าน bookmarks) | M : N | ผู้ใช้บันทึกได้หลายเกม และเกมถูกบันทึกโดยหลายคน |

## หน้าในแอป → ตาราง

| หน้า | ใช้ตาราง |
|---|---|
| Login / Register | `users` |
| Home / Feed, Explore Games, Hidden Gems | `games` + `reviews` (คำนวณคะแนนเฉลี่ยตอน query) |
| Game Details | `games` + `users` + `reviews` + `bookmarks` |
| Bookmarks | `bookmarks` + `games` |
| Profile (Player / Developer), Create Game | `users`, `games` |

Query ตัวอย่างของทุกหน้าอยู่ใน `sqlite/queries.sql`

## สิ่งที่ตัดออกจากฉบับก่อนเพื่อให้ง่ายขึ้น
- ตาราง `genres` → เปลี่ยนเป็นคอลัมน์ `games.genre` (TEXT + CHECK จำกัดค่าที่ใส่ได้)
- View `v_game_summary`, `v_hidden_gems` → เขียนเป็น query ธรรมดาใน `sqlite/queries.sql`
- คอลัมน์ `description`, `updated_at`, FULLTEXT index และ type แบบ `UNSIGNED` / `TINYINT`
- `bookmarks` เปลี่ยนจาก PK คู่ (`user_id`, `game_id`) เป็น `bookmark_id` ตัวเดียว
