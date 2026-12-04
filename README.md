# IndieNest

แอป Community บน iOS สำหรับค้นหา แบ่งปัน และรีวิวเกม Indie จาก itch.io พัฒนาด้วย **SwiftUI + SQLite (GRDB)**  
โปรเจกต์วิชา **CSC361 B02 Programming for Digital Innovation 2**

**ปัญหาที่ต้องการแก้:** Community ของ itch.io ใหญ่และมีเกมจำนวนมาก แต่ยังไม่มีพื้นที่บนมือถือที่เน้นรีวิว จัดอันดับ และช่วยค้นหาเกมนอกกระแสคุณภาพดี (**Hidden Gems**) ได้ง่ายเท่าเกมกระแสหลัก

> 📖 คู่มือพรีเซนต์ สคริปต์ Demo และโพยแก้โค้ดสด (< 10 นาที) อ่านต่อได้ที่ **[ORAL_TEST_GUIDE.md](ORAL_TEST_GUIDE.md)**

---

## 🎯 ความสอดคล้องกับเกณฑ์ Rubric Score (24% + 11% = 35%)

| ส่วนที่ | เกณฑ์การประเมิน | Weight | คะแนนเต็ม | ความพร้อมของ IndieNest |
|---|---|---:|---:|---|
| 1 | ข้อ 1: เวลากำหนดส่ง & ติดตั้งใช้งาน (TestFlight / อุปกรณ์จริง) | 1 | 3% | มีขั้นตอน Sign, TestFlight และแผนสำรอง USB Xcode (`ORAL_TEST_GUIDE.md`) |
| 1 | ข้อ 2: ความสมบูรณ์ของโปรแกรม 100% & ไม่พบ Error | 1 | 3% | ครบทั้งฝั่ง Player & Developer + **Unit Tests 35 เคส (8 ไฟล์)** + จัดการ Error ครบ |
| 1 | ข้อ 3: ความซับซ้อนและนวัตกรรม (**> 5 ฟีเจอร์ศึกษาเอง**) | **3** | **9%** | พัฒนาและอธิบายได้ **7 ฟีเจอร์ที่ศึกษาด้วยตนเอง** |
| 1 | ข้อ 4: การนำเสนอรายกลุ่ม/บุคคล & แก้ไข Source Code | **3** | **9%** | แบ่งหน้าที่ Chakawee vs โดจิ, Demo 3 นาที และแผนผังไฟล์แยก Layer ชัดเจน |
| 2 | ข้อ 5: สอบปฏิบัติแก้โค้ดสดและอธิบายได้ (**< 10 นาที**) | — | **11%** | มี Live Coding Cheat Sheet 6 แนวโจทย์พร้อมจุดแก้โค้ดใน `ORAL_TEST_GUIDE.md` |

---

## 🚀 7 ฟีเจอร์ที่ศึกษาด้วยตนเอง (> 5 ฟีเจอร์ — เกณฑ์ข้อ 3)

1. **GRDB + Relational SQLite & Safe Schema Migration (`DatabaseMigrator`)**  
   ออกแบบ 4 ตารางเชื่อม PK/FK (`ON DELETE CASCADE`) และเขียน Migration เพิ่มคอลัมน์ `trailer_url` กับถอด `CHECK` 5 หมวดหมู่เดิมเป็น 18 หมวดหมู่ของ itch.io โดยปิด Foreign Key ชั่วคราวไม่ให้รีวิว/บุ๊กมาร์กหาย (`IndieNest/Database/DatabaseManager.swift`)
2. **2-Layer Role-Based Access Control (RBAC) & `CryptoKit` SHA-256**  
   เข้ารหัสรหัสผ่านด้วย SHA-256 และล็อกสิทธิ์ 2 ชั้น (ซ่อนปุ่มใน UI + ตรวจ `role` และ `ownerId` ซ้ำในฐานข้อมูล) แยกสิทธิ์ Player กับ Developer (`IndieNest/Auth/AuthManager.swift`, `IndieNest/Database/DatabaseManager.swift`)
3. **Automatic Open Graph Web Scraping (`ItchCoverFetcher`)**  
   โหลด HTML หน้าเกมบน itch.io แบบ `async/await` (`URLSession`) แล้วใช้ Regex แกะ `<meta property="og:image">` ดึงรูปปกอัตโนมัติ พร้อมแยก parser ไว้เทสแบบออฟไลน์ (`IndieNest/Database/ItchCoverFetcher.swift`)
4. **Hybrid In-App YouTube Player (`WKWebView` + `SFSafariViewController`)**  
   แกะ Video ID 4 รูปแบบ (`watch?v=`, `youtu.be/`, `shorts/`, `embed/`) ฝังตัวเล่น `playsinline=1` พร้อมแนบ HTTP Header `Referer` แก้ YouTube Error 153 และมีปุ่มเปิดเต็มจอในแอปสำรอง (`IndieNest/Views/GameDetail/TrailerPlayerView.swift`, `IndieNest/Database/YouTubeLink.swift`)
5. **Dynamic SQL Aggregation (`GROUP BY` + `HAVING`) สำหรับระบบ Hidden Gems**  
   เขียน SQL คำนวณ `COUNT(r.review_id)` และ `AVG(r.rating)` แบบ Real-time คัดเกมที่มีรีวิว 1–5 รีวิว และคะแนนเฉลี่ย `>= 4.0` ดาว (`IndieNest/Database/DatabaseManager.swift`)
6. **Adaptive Theme System & Accessibility (`AppTheme` + VoiceOver)**  
   ระบบสี Light/Dark Mode อัตโนมัติครอบคลุม 18 หมวดหมู่เกมใน `GameGenre` และรองรับ VoiceOver / `accessibilityAdjustableAction` (`IndieNest/AppTheme.swift`, `IndieNest/Views/GameDetail/StarRatingView.swift`, `IndieNest/Views/Components/GameCardView.swift`)
7. **Automated Unit Testing ด้วย Swift Testing (`@Test` / `#expect`) & Dependency Injection**  
   สร้างฐานข้อมูลสำเนาชั่วคราว (`temporaryDirectory` + UUID) และ `UserDefaults` แยกชุด ทดสอบ 35 เคสแบบแยกอิสระไม่แตะข้อมูลจริง (`IndieNestTests/`)

---

## ✅ ความสมบูรณ์ของฟีเจอร์ 100%, Unit Tests 35 เคส และการจัดการ Error (เกณฑ์ข้อ 2)

### ความครบถ้วนของฟีเจอร์ (Player vs Developer)

| ฟีเจอร์ / หน้าจอ | Player | Developer | ไฟล์หลัก |
|---|:---:|:---:|---|
| เข้าสู่ระบบ / สมัครสมาชิก / จำ Session | ✅ | ✅ | `AuthManager.swift`, `LoginView.swift`, `RegisterView.swift` |
| Home Feed (เรียงล่าสุด + Pull-to-refresh) | ✅ | ✅ | `HomeFeedView.swift` |
| Explore (ค้นหา + กรอง 18 หมวด + Sort) | ✅ | ✅ | `ExploreView.swift` |
| Hidden Gems (1–5 รีวิว, เฉลี่ย >= 4.0) | ✅ | ✅ | `HiddenGemsView.swift` |
| Game Detail (ปก, itch.io, Trailer, รีวิว 1 ครั้ง/แก้ได้, Bookmark) | ✅ | ✅ | `GameDetailView.swift`, `ReviewSection.swift`, `TrailerPlayerView.swift` |
| Bookmarks (ดูรายการ + ลบ 2 วิธี / Swipe) | ✅ | ✅ | `BookmarksView.swift` |
| Profile & My Games (โพสต์ / แก้ไข / ลบเกมของตัวเอง) | เฉพาะ Profile | ✅ ครบทั้งหมด | `ProfileView.swift`, `MyGamesView.swift`, `CreateGameView.swift`, `EditGameView.swift` |

### ผล Unit Tests 35 เคส (8 ไฟล์ใน `IndieNestTests/` — กด `⌘U` ใน Xcode)

| ไฟล์เทส | จำนวน (`@Test`) | ขอบเขตที่ทดสอบ |
|---|---:|---|
| `DatabaseManagerTests.swift` | 10 | Feed ล่าสุด, คะแนนเฉลี่ย, Hidden Gems, ค้นหา/กรอง/เรียง, Login/Register, Upsert รีวิว, Bookmark, สร้าง/ลบเกม |
| `AuthManagerTests.swift` | 7 | Login สำเร็จ/ผิด/ช่องว่าง, Dev login, สมัครแล้วล็อกอินทันที, Error สมัคร, จำ Session & Logout |
| `PermissionTests.swift` | 4 | Player โพสต์ไม่ได้, Dev อื่นลบ/แก้เกมคนอื่นไม่ได้, เจ้าของแก้เกมได้ |
| `ProfileTests.swift` | 4 | นับรีวิวต่อผู้ใช้, ดึงเกมของ Dev, โพสต์/ลบใน My Games, Validate ฟอร์มสร้างเกม |
| `BookmarksTests.swift` | 4 | ดึง Bookmark รายบุคคล, ลบ Bookmark, ลบรายการที่ไม่มีไม่ Error, เรียงล่าสุดก่อน |
| `ItchCoverTests.swift` | 3 | แกะ `og:image` จาก HTML (สลับลำดับ attribute และกรณีไม่มีรูป) |
| `TrailerTests.swift` | 2 | บันทึก/อ่าน `trailer_url` ใน DB และแกะ Video ID ของ YouTube ทุกรูปแบบ |
| `IndieNestTests.swift` | 1 | เทมเพลตตั้งต้นจาก Xcode |
| **รวมทั้งหมด** | **35 เคส** | **รันแยกอิสระบนสำเนา `test.db` ทุกเคส** |

**การรับมือ Error / Edge Cases:** `AppError` 7 กรณีแสดงข้อความภาษาไทยชัดเจน (`usernameTaken`, `emailTaken`, `invalidRating`, `emptyField`, `notDeveloper`, `notOwner`, `databaseMissing`), Fallback ไอคอนจอยเกมเมื่อไม่มีปก, ตรวจ scheme `http/https` ใน `YouTubeLink.webURL()` และ `itchLink()` ป้องกัน `SFSafariViewController` แครช, แสดง `ContentUnavailableView` เมื่อรายการว่าง และล็อกปุ่ม `isSaving` กันกดโพสต์ซ้ำ

---

## 📱 การติดตั้งบนอุปกรณ์จริง & TestFlight (เกณฑ์ข้อ 1)

1. **ติดตั้งลง iPhone จริงผ่าน Xcode (สาย USB / Wi-Fi):** เปิด `IndieNest.xcodeproj` → เลือก Target `IndieNest` → แท็บ **Signing & Capabilities** เลือก **Team** และตั้ง **Bundle Identifier** ไม่ซ้ำ → เปิด **Developer Mode** บน iPhone (`Settings → Privacy & Security → Developer Mode`) → กด Run (`⌘R`)
2. **อัปโหลดขึ้น TestFlight:** เลือกปลายทาง **Any iOS Device (arm64)** → `Product → Archive` → **Distribute App → App Store Connect → Upload** → เพิ่มผู้ใช้ใน Internal Testing แล้วติดตั้งผ่านแอป **TestFlight**

*(ดูเช็กลิสต์และแผนสำรองวันสอบเพิ่มเติมใน `ORAL_TEST_GUIDE.md`)*

---

## 🗄️ ฐานข้อมูล SQLite (4 ตาราง) และ GRDB

| ไฟล์ | หน้าที่ |
|---|---|
| `database/ER_Diagram.md` | ER Diagram 4 ตาราง (`users`, `games`, `reviews`, `bookmarks`) และกติกา PK/FK |
| `database/sqlite/schema.sql` | สร้าง 4 ตาราง พร้อม `PRAGMA foreign_keys = ON` และ `ON DELETE CASCADE` |
| `database/sqlite/indienest.db` / `test.db` | ฐานข้อมูลตัวอย่าง / ฐานข้อมูลทดสอบ (`DatabaseManager.fileName = "test.db"`) |
| `database/sqlite/test_data.sql` / `seed.sql` | ข้อมูลทดสอบ 8 บัญชี + 5 เกม / ข้อมูลตัวอย่าง |
| `database/sqlite/queries.sql` | Query ตัวอย่างของแต่ละหน้า |
| `IndieNest/Database/DatabaseManager.swift` | ศูนย์รวมฟังก์ชันที่ UI เรียกใช้ (`DatabaseManager.shared`) |
| `IndieNest/Database/DatabaseTestView.swift` | หน้าจอตรวจสอบข้อมูล 4 ตารางใน Xcode Canvas |

### สร้างฐานข้อมูลใหม่จาก SQL
หลังแก้ `schema.sql`, `seed.sql` หรือ `test_data.sql` ให้รันคำสั่งด้านล่างเพื่อสร้าง `.db` ใหม่และคัดลอกเข้า `IndieNest/Database/`:
```bash
sh database/sqlite/build.sh
```
> หมายเหตุ: แอปคัดลอก `.db` จาก Bundle ไปยัง Application Support ในครั้งแรกที่เปิด หากแก้ไฟล์ `.db` ระหว่างพัฒนา ให้ลบแอปออกจาก Simulator แล้วกด Run ใหม่

---

## 🔑 บัญชีสำหรับ Login ทดสอบ (`test.db`)

รหัสผ่านทุกบัญชีคือ **`test1234`** (เก็บใน DB เป็น **SHA-256 hash**) พิมพ์ได้ทั้ง **Username** หรือ **Email**:

| Username | Email | Password | บทบาท | กรณีทดสอบใน `test.db` |
|---|---|---|---|---|
| `player1` | `player1@test.com` | `test1234` | Player | มี 3 รีวิว และบุ๊กมาร์ก 2 เกม |
| `player2` | `player2@test.com` | `test1234` | Player | มี 2 รีวิว และบุ๊กมาร์ก 1 เกม |
| `player3` | `player3@test.com` | `test1234` | Player | ไม่มีบุ๊กมาร์ก (ทดสอบหน้า Saved ว่าง) |
| `player4`–`player6` | `player4`–`6@test.com` | `test1234` | Player | ผู้เล่นทั่วไป |
| `dev1` | `dev1@test.com` | `test1234` | Developer | เจ้าของ `Horror Game`, `Puzzle Game` |
| `dev2` | `dev2@test.com` | `test1234` | Developer | เจ้าของ `Adventure Game`, `Action Game`, `Other Game` |

```text
เปิดแอป → AuthManager ตรวจ loggedInUserId ใน UserDefaults
            ├─ ไม่มี → LoginView (หรือไป RegisterView)
            └─ มี   → ContentView / MainTabView (5 แท็บ) ทันทีผ่าน @Observable
```

---

## 👥 การแบ่งงานในทีม (เกณฑ์ข้อ 4)

| สมาชิก | GitHub | ความรับผิดชอบหลัก |
|---|---|---|
| Chakawee | `@MANOI1987` | Database (`schema.sql`, `DatabaseManager.swift`), Auth (`AuthManager`, `LoginView`, `RegisterView`), `Profile/`, `Bookmarks/` |
| โดจิ | `@dojizaza` | `MainTabView`, `GameCardView`, `HomeFeedView`, `ExploreView`, `HiddenGemsView`, `GameDetail/` |

รายละเอียดลำดับการทำงานในทีมดูเพิ่มเติมได้ที่ [TEAM_PLAN.md](TEAM_PLAN.md) และสคริปต์พรีเซนต์ + Live Coding Cheat Sheet (< 10 นาที) ดูได้ที่ [ORAL_TEST_GUIDE.md](ORAL_TEST_GUIDE.md)
