# IndieNest — คู่มือเตรียมพรีเซนต์และสอบ Oral Test + Live Coding

คู่มือนี้จัดโครงสร้างตาม **เกณฑ์ Rubric Score ทั้ง 5 ข้อ (24% + 11% = 35%)** เพื่อใช้เตรียมตัวก่อนเข้าห้องสอบและเปิดอ้างอิงระหว่างพรีเซนต์ / แก้โค้ดสด

---

## สรุปเกณฑ์คะแนน Rubric Score (35% ของรายวิชา)

| ส่วนที่ | เกณฑ์การประเมิน | Weight | คะแนนเต็ม | เป้าหมายคะแนนเต็ม (Score 3) |
|---|---|---:|---:|---|
| 1 | ข้อ 1: เวลากำหนดส่ง & การติดตั้งใช้งาน | 1 | **3%** | ส่งตรงเวลา และติดตั้งใช้งานบน **TestFlight และอุปกรณ์จริง** |
| 1 | ข้อ 2: ความสมบูรณ์ของโปรแกรม & Error | 1 | **3%** | ฟีเจอร์ครบถ้วน **100%** และ **ไม่พบ Error** |
| 1 | ข้อ 3: ความซับซ้อนและนวัตกรรม | **3** | **9%** | มี **ฟีเจอร์ที่ศึกษาด้วยตนเอง > 5 ฟีเจอร์** (เรามี 7 ฟีเจอร์) และอธิบายการใช้งานได้ |
| 1 | ข้อ 4: การนำเสนอรายกลุ่ม/บุคคล | **3** | **9%** | นำเสนอชัดเจน และ **แก้ปัญหา / แก้ไข Source Code ได้ดี** |
| 2 | ข้อ 5: สอบปฏิบัติแก้โค้ดสด (Live Coding) | — | **11%** | แก้โค้ดตามโจทย์พร้อมอธิบายได้ภายใน **< 10 นาที** |

---

## ส่วนที่ 1: คะแนนโปรเจกต์ (24%)

### ข้อ 1 — เวลากำหนดส่ง และติดตั้งใช้งานบน TestFlight / อุปกรณ์จริง (3%)

#### เช็กลิสต์ติดตั้งลง iPhone จริงผ่าน Xcode (Local Build & Sign)
1. เปิด `IndieNest.xcodeproj` ใน Xcode → เลือก Target **IndieNest** → แท็บ **Signing & Capabilities**
2. ติ๊ก **Automatically manage signing** → เลือก **Team** (Apple ID / Developer Team) และตั้ง **Bundle Identifier** ให้ไม่ซ้ำ (เช่น `com.<team>.indienest`)
3. เสียบ iPhone เข้ากับ Mac → เปิดโหมดนักพัฒนาบน iPhone (`Settings → Privacy & Security → Developer Mode → ON` แล้วรีสตาร์ต)
4. หากใช้ Personal Team ให้กดเชื่อถือโปรไฟล์บน iPhone (`Settings → General → VPN & Device Management → Trust`)
5. เลือกอุปกรณ์ iPhone จริงที่แถบด้านบนของ Xcode แล้วกด Run (`⌘R`)

#### ขั้นตอนอัปโหลดขึ้น TestFlight
1. ปรับ **Version / Build** ในแท็บ General ของ Target `IndieNest` และเลือกปลายทางเป็น **Any iOS Device (arm64)**
2. เมนู **Product → Archive** รอจนหน้า Organizer เปิดขึ้น
3. กด **Distribute App → App Store Connect → Upload** จนอัปโหลดสำเร็จ
4. เข้า **App Store Connect → TestFlight → Internal Testing** เพิ่มผู้ทดสอบ (และอาจารย์หากต้องการ) แล้วกดลิงก์ติดตั้งผ่านแอป **TestFlight** บน iPhone

#### แผนสำรองวันสอบ (Fallback Plan)
- เตรียมสาย USB-C/Lightning ที่ใช้งานได้จริง + เปิด Xcode ค้างไว้ล่วงหน้า: หากเน็ต/TestFlight ช้า สามารถเสียบสายแล้วกด `⌘R` รันลง iPhone จริงหรือ Simulator ได้ทันที
- ก่อนเข้าสอบ หากเคยทดลองเล่นในเครื่องค้างไว้ให้ **ลบแอปออกจากเครื่อง/Simulator แล้วลงใหม่** เพื่อให้ `copyDatabaseIfNeeded()` คัดลอก `test.db` ชุดตั้งต้นที่สะอาดมาใช้งาน

---

### ข้อ 2 — ความสมบูรณ์ของโปรแกรม 100% และไม่พบ Error (3%)

#### ตารางยืนยันฟีเจอร์ครบ 100% ทั้งสองบทบาท

| หน้าจอ / ระบบ | ฟังก์ชันที่ทำงานสมบูรณ์ | สิทธิ์ที่รองรับ |
|---|---|---|
| **Auth (`Login` / `Register`)** | ล็อกอินด้วย Username หรือ Email, สมัครสมาชิกเลือกบทบาท, จำ Session ผ่าน `UserDefaults`, ออกจากระบบพร้อมยืนยัน | Player & Developer |
| **Tab 1: Home (`HomeFeedView`)** | แสดงเกมทั้งหมดเรียงใหม่สุดก่อน, คะแนนเฉลี่ย + จำนวนรีวิว + ป้ายสีประเภทเกม, Pull-to-refresh, โหลดใหม่ทุก `.onAppear` | Player & Developer |
| **Tab 2: Explore (`ExploreView`)** | ค้นหาชื่อเกมแบบ Real-time, กรองได้ทั้ง `All` + 18 หมวดหมู่ของ itch.io, สลับเรียง `Latest` / `Highest Rated` | Player & Developer |
| **Tab 3: Gems (`HiddenGemsView`)** | คัดเกมนอกกระแสที่มี 1–5 รีวิว และคะแนนเฉลี่ย `>= 4.0` อัตโนมัติ, แสดงหน้าว่างพร้อมคำแนะนำเมื่อไม่มีข้อมูล | Player & Developer |
| **Tab 4: Saved (`BookmarksView`)** | แสดงเกมที่บันทึกเรียงล่าสุดขึ้นก่อน, ลบออกได้ 2 วิธี (ปุ่มไอคอนมุมขวาบนการ์ด หรือปัดซ้าย), Pull-to-refresh | Player & Developer |
| **Game Detail (`GameDetailView`)** | ปกเกม, ป้ายประเภท, ปุ่มเปิด itch.io, ตัวเล่น YouTube ในแอป + ปุ่มเต็มจอ, ปุ่ม Bookmark, รีวิว 1 คน/1 เกม (เขียนและแก้ไขได้) | Player & Developer (ปุ่มดินสอเฉพาะ Dev เจ้าของเกม) |
| **Tab 5: Profile & My Games** | แสดงสถิติกิจกรรม (รีวิว, บุ๊กมาร์ก, เกมที่โพสต์), จัดการเกมของตัวเอง: **สร้าง (ดึงปกอัตโนมัติ) / แก้ไข / ปัดซ้ายลบ** | My Games เฉพาะ Developer |

#### ผล Unit Tests ครบทั้ง 8 ไฟล์ (35 เคส — กด `⌘U` ใน Xcode)

| ไฟล์ใน `IndieNestTests/` | จำนวน (`@Test`) | รายละเอียดที่ทดสอบ |
|---|---:|---|
| `DatabaseManagerTests.swift` | 10 | Feed ล่าสุด, คะแนนเฉลี่ย, Hidden Gems, ค้นหา/กรอง/เรียง, Login/Register, รีวิวซ้ำ/แก้, Bookmark, สร้าง/ลบเกม |
| `AuthManagerTests.swift` | 7 | Login สำเร็จ/รหัสผิด/ว่าง, Dev login, สมัครแล้วล็อกอินทันที, Error สมัคร, จำ Session & Logout |
| `PermissionTests.swift` | 4 | Player โพสต์เกมไม่ได้, Dev อื่นลบ/แก้เกมคนอื่นไม่ได้, เจ้าของแก้เกมตัวเองได้ |
| `ProfileTests.swift` | 4 | นับรีวิวต่อผู้ใช้, ดึงเกมของ Dev, โพสต์/ลบจาก My Games, Validate ฟอร์มสร้างเกม |
| `BookmarksTests.swift` | 4 | ดึง Bookmark ต่อผู้ใช้, ลบ Bookmark, ลบเกมที่ไม่มีไม่ Error, เรียงล่าสุดก่อน |
| `ItchCoverTests.swift` | 3 | แกะ `og:image` ทั้งลำดับปกติ/สลับ attribute และกรณีไม่มีรูปปก |
| `TrailerTests.swift` | 2 | บันทึก/อ่าน `trailer_url` ใน SQLite และแกะ YouTube Video ID ทุกรูปแบบ |
| `IndieNestTests.swift` | 1 | เทมเพลตตั้งต้นจาก Xcode |
| **รวม** | **35 เคส** | **ทุกเทสทำงานบนสำเนา `test.db` ใน `temporaryDirectory` แยกชุดอิสระ** |

#### การจัดการ Error และ Edge Cases เพื่อไม่ให้แอปแครช
- **`AppError` 7 กรณีภาษาไทย** (`DatabaseManager.swift`): `usernameTaken`, `emailTaken`, `invalidRating`, `emptyField`, `notDeveloper`, `notOwner`, `databaseMissing`
- **รูปปกเกม Fallback:** ถ้าดึง `og:image` ไม่ได้ หรือโหลดไม่ขึ้น จะแสดงกล่องสีเทาพร้อมไอคอนจอยเกมแทน ไม่แครชและยังโพสต์เกมได้
- **ลิงก์เว็บปลอดภัย:** `YouTubeLink.webURL(from:)` และ `GameDetailView.itchLink(of:)` ตรวจ `http`/`https` ก่อนส่งเข้า `SFSafariViewController` หรือ `Link` (ป้องกันแครชจาก URL ผิดรูปแบบ)
- **กันกดบันทึกซ้ำ & หน้าว่าง:** `CreateGameView` ใช้ `isSaving` แสดง `ProgressView` ระหว่างดึงปก, ทุกหน้าที่มีรายการใช้ `ContentUnavailableView` เมื่อข้อมูลว่าง และทุก `try` มี `do/catch` แสดงข้อความ Error บนหน้าจอ

---

### ข้อ 3 — ความซับซ้อนและนวัตกรรม: 7 ฟีเจอร์ที่ศึกษาด้วยตนเอง (9% — Weight 3)

1. **GRDB + Relational SQLite & Safe Schema Migration (`DatabaseMigrator`)**
   - **ไฟล์:** `IndieNest/Database/DatabaseManager.swift`
   - **กลไก:** ใช้ `DatabaseQueue` คุมคิวอ่าน/เขียนทีละคำสั่ง เชื่อม 4 ตารางด้วย PK/FK (`ON DELETE CASCADE`) ตอนเปิดแอปเรียก `migrate()` เช็กเพิ่มคอลัมน์ `trailer_url` และใช้ `DatabaseMigrator` (`removeGenreCheck`) ปิด Foreign Key ชั่วคราวเพื่อสร้างตาราง `games_new` ถอด `CHECK` 5 หมวดหมู่เดิมออกเป็น 18 หมวดหมู่ของ itch.io พร้อมคงเลข `sqlite_sequence`
   - **ประโยคสรุปตอบอาจารย์:** *"เราใช้ GRDB `DatabaseMigrator` ย้ายโครงสร้างตารางเพื่อขยายเป็น 18 หมวดหมู่โดยปิด FK ชั่วคราว ทำให้รีวิวและบุ๊กมาร์กเก่าไม่โดน `ON DELETE CASCADE` ลบตามครับ"*

2. **2-Layer Role-Based Access Control (RBAC) & `CryptoKit` SHA-256**
   - **ไฟล์:** `IndieNest/Auth/AuthManager.swift`, `IndieNest/Database/DatabaseManager.swift`
   - **กลไก:** แปลงรหัสผ่านด้วย `SHA256.hash` ก่อนบันทึกและเทียบตอน Login ส่วนสิทธิ์แยก 2 ชั้น: ชั้น UI ซ่อนเมนู `My Games` / ปุ่มแก้ไขเมื่อไม่ใช่เจ้าของ และชั้น DB (`createGame`, `updateGame`, `deleteGame`) ตรวจ `role == "developer"` และ `ownerId == user_id` ก่อนเขียนข้อมูล พร้อม Parameterized `?` กัน SQL Injection
   - **ประโยคสรุปตอบอาจารย์:** *"เราล็อกสิทธิ์ 2 ชั้นทั้งซ่อนปุ่มที่หน้าจอและตรวจ `role`/`ownerId` ซ้ำใน SQLite transaction เพื่อไม่ให้ Player โพสต์เกมหรือ Dev แก้เกมคนอื่นได้ครับ"*

3. **Automatic Open Graph Web Scraping (`ItchCoverFetcher`)**
   - **ไฟล์:** `IndieNest/Database/ItchCoverFetcher.swift`, `IndieNest/Profile/CreateGameView.swift`
   - **กลไก:** ใช้ `URLSession.shared.data(for:)` แบบ `async/await` (timeout 10 วินาที, ใส่ `User-Agent: Mozilla/5.0`) ดึง HTML จากหน้าเกม itch.io แล้วใช้ `NSRegularExpression` แกะลิงก์รูปจาก `<meta property="og:image">` (รองรับทั้งสลับลำดับ attribute และแปลง `&amp;` เป็น `&`) โดยแยก `coverURL(fromHTML:)` ออกมาให้ทดสอบแบบออฟไลน์ได้
   - **ประโยคสรุปตอบอาจารย์:** *"ผู้พัฒนาแค่วางลิงก์ itch.io แอปจะไปดึงรูปปกจากแท็ก `og:image` มาให้อัตโนมัติแบบ `async/await` โดยไม่ต้องอัปโหลดรูปเองครับ"*

4. **Hybrid In-App YouTube Player (`WKWebView` + `SFSafariViewController`)**
   - **ไฟล์:** `IndieNest/Views/GameDetail/TrailerPlayerView.swift`, `IndieNest/Database/YouTubeLink.swift`
   - **กลไก:** `YouTubeLink.videoID(from:)` แกะ ID จาก 4 รูปแบบ (`watch?v=`, `youtu.be/`, `shorts/`, `embed/`) แล้ว `YouTubePlayerView` (`UIViewRepresentable`) ห่อ `WKWebView` เล่นแบบ `playsinline=1` พร้อมส่ง Header `Referer: https://indienest.app` แก้ YouTube Error 153 และใช้ `Coordinator.loadedID` กันโหลดซ้ำ รวมถึงมี `SafariView` เปิดเต็มจอในแอปเป็นตัวสำรอง
   - **ประโยคสรุปตอบอาจารย์:** *"เราฝังตัวเล่น YouTube ในหน้าแอปด้วย `WKWebView` และแก้ปัญหา Error 153 ด้วยการส่ง `Referer` Header พร้อม `SFSafariViewController` สำรองกรณีคลิปห้าม Embed ครับ"*

5. **Dynamic SQL Aggregation (`GROUP BY` + `HAVING`) สำหรับระบบ Hidden Gems**
   - **ไฟล์:** `IndieNest/Database/DatabaseManager.swift` (`fetchHiddenGems()`, `gameSummarySQL`)
   - **กลไก:** JOIN `games` → `users` → `reviews` แล้วใช้ `GROUP BY g.game_id` คำนวณ `AVG(r.rating)` และ `COUNT(r.review_id)` แบบ Real-time จากนั้นคัดกรองด้วย `HAVING COUNT(r.review_id) BETWEEN 1 AND 5 AND AVG(r.rating) >= 4.0` (ไม่ใช้ `WHERE` เพราะต้องกรองหลังคำนวณค่ากลุ่ม)
   - **ประโยคสรุปตอบอาจารย์:** *"หน้า Hidden Gems คำนวณคะแนนเฉลี่ยและจำนวนรีวิวแบบ Real-time จากตาราง `reviews` ด้วย `GROUP BY` + `HAVING` เพื่อดันเกมคุณภาพดีที่รีวิวยังไม่เกิน 5 ครับ"*

6. **Adaptive Theme System & Accessibility (`AppTheme` + VoiceOver)**
   - **ไฟล์:** `IndieNest/AppTheme.swift`, `IndieNest/Views/GameDetail/StarRatingView.swift`, `IndieNest/Views/Components/GameCardView.swift`
   - **กลไก:** `AppTheme` สร้างสีที่ปรับตาม Light/Dark Mode อัตโนมัติ (`UIColor { traits in ... }`), แบ่งสีป้าย Tag ครบ 18 หมวดหมู่ (`genreTagColors`), ทำ `.appCard()` เป็นสไตล์กลาง ส่วน `GameCardView` รวม VoiceOver เป็นประโยคเดียว (`.accessibilityElement(children: .combine)`) และ `StarRatingView` รองรับการปัดปรับดาวด้วย `.accessibilityAdjustableAction`
   - **ประโยคสรุปตอบอาจารย์:** *"นอกจากรองรับ Light/Dark Mode และสีแยก 18 หมวดเกมแล้ว เรายังใส่ Accessibility Labels และปัดเพิ่ม/ลดดาวสำหรับผู้ใช้ VoiceOver ด้วยครับ"*

7. **Automated Unit Testing ด้วย Swift Testing (`@Test` / `#expect`) & Dependency Injection**
   - **ไฟล์:** `IndieNestTests/*.swift`, `IndieNest/Auth/AuthManager.swift`, `IndieNest/Database/DatabaseManager.swift`
   - **กลไก:** ออกแบบ `DatabaseManager(path:)` และ `AuthManager(db:defaults:)` ให้ฉีดฐานข้อมูลและ `UserDefaults` เข้าทาง `init` ได้ ทำให้ทุกเทสคัดลอก `test.db` ไป `temporaryDirectory` ด้วยชื่อสุ่ม `UUID` และทดสอบครบทั้ง 35 เคสได้โดยไม่แตะข้อมูลจริงของแอป
   - **ประโยคสรุปตอบอาจารย์:** *"เราใช้ Dependency Injection ทำให้รันเทส 35 เคสบนไฟล์ฐานข้อมูลสำเนาชั่วคราวแบบแยกอิสระได้ตลอดเวลาโดยข้อมูลจริงไม่เปลี่ยนครับ"*

---

### ข้อ 4 — การนำเสนอรายกลุ่ม/บุคคล และแผนผังไฟล์โค้ด (9% — Weight 3)

#### แบ่งหน้าที่พรีเซนต์รายบุคคล

| ผู้พูด | ช่วงที่รับผิดชอบ | ประเด็นหลักที่ต้องเล่า |
|---|---|---|
| **Chakawee (`@MANOI1987`)** | ฐานข้อมูล, ความปลอดภัย, Auth, Profile & Bookmarks | โครงสร้าง 4 ตาราง + `build.sh`, `DatabaseManager` (Migration, RBAC 2 ชั้น, SHA-256), `AuthManager` + Session, `MyGamesView` / `CreateGameView` (`ItchCoverFetcher`), `BookmarksView`, Unit Tests 35 เคส |
| **โดจิ (`@dojizaza`)** | UI/UX, เมนูหลัก, การค้นหา, Hidden Gems & Detail | `MainTabView` 5 แท็บ, การ์ดกลาง `GameCardView` + `AppTheme`, `HomeFeedView`, `ExploreView` (18 หมวด + Sort), `HiddenGemsView`, `GameDetailView` + `ReviewSection` + `TrailerPlayerView` (YouTube Error 153) |

#### สคริปต์ Demo สด 3 นาที (ใช้ `test.db` — รหัสผ่าน `test1234` ทุกบัญชี)
1. **Login เป็น Player (`player1` / `test1234`):** เข้าหน้า **Home** ชี้ให้เห็นเกมเรียงจากใหม่สุด พร้อมดาวเฉลี่ยและป้ายสีประเภทเกม
2. **Explore & Hidden Gems:** กด **Explore** พิมพ์ค้นหา + กดกรองหมวด + สลับเรียง `Highest Rated` → กด **Gems** ชี้ `Puzzle Game` (2 รีวิว 4.5★) และ `Other Game` (3 รีวิว 4.0★) อธิบายว่า `Horror Game` (6 รีวิว) ไม่ติดเพราะรีวิวเกิน 5
3. **Game Detail, Review & Bookmark:** กดเข้า `Action Game` (0 รีวิว) → เขียนรีวิว 5 ดาว → คะแนนอัปเดตทันที → กด Bookmark มุมขวาบน → เปิดแท็บ **Saved** และ **Profile** (ให้เห็นว่า Player ไม่มีเมนู `My Games`)
4. **สลับเป็น Developer (`dev1` / `test1234`):** Logout → Login `dev1` → **Profile → เกมของฉัน (My Games)** → กด `+` โพสต์เกมใหม่ (ใส่ลิงก์ itch.io จริง + ลิงก์ YouTube Trailer) โชว์ดึงรูปปกอัตโนมัติ → กลับหน้า **Home** เกมขึ้นบนสุด + เล่น Trailer ในหน้า Detail → ทดลองแก้ไข (`EditGameView`) และปัดซ้ายลบ

#### แผนผังชี้จุดไฟล์โค้ดแยกตาม Layer (เปิดตอบอาจารย์ทันที)

| Layer | โฟลเดอร์ / ไฟล์สำคัญ | ใช้เปิดเมื่อถูกถามเรื่อง... |
|---|---|---|
| **App & Theme** | `IndieNest/IndieNestApp.swift`, `ContentView.swift`, `AppTheme.swift` | จุดเริ่มแอป, การสลับหน้า Login/Home, สี Light/Dark Mode, `.appCard()` |
| **UI — ฝั่งดูและค้นหา** | `IndieNest/Views/` (`MainTabView`, `GameCardView`, `HomeFeedView`, `ExploreView`, `HiddenGemsView`, `GameDetailView`, `ReviewSection`, `StarRatingView`, `TrailerPlayerView`) | 5 แท็บ, Filter/Sort, Hidden Gems UI, รีวิว VStack, ดาว VoiceOver, เล่น YouTube |
| **UI — สมาชิก & จัดการเกม** | `IndieNest/Auth/` (`LoginView`, `RegisterView`), `IndieNest/Bookmarks/` (`BookmarksView`), `IndieNest/Profile/` (`ProfileView`, `MyGamesView`, `CreateGameView`, `EditGameView`) | ฟอร์มสมัคร/ล็อกอิน, ลบ Bookmark 2 วิธี, ฟอร์มโพสต์/แก้/ลบเกมของ Dev |
| **Auth Logic** | `IndieNest/Auth/AuthManager.swift` | `@Observable`, จำ `loggedInUserId` ใน `UserDefaults`, `isDeveloper` |
| **Database & Helpers** | `IndieNest/Database/` (`DatabaseManager`, `ItchCoverFetcher`, `YouTubeLink`, `DatabaseTestView`), `database/sqlite/` (`schema.sql`, `build.sh`, `queries.sql`) | SQL ทุกหน้า, Migration, RBAC, SHA-256, แกะ `og:image`, แกะลิงก์ YouTube |
| **Models** | `IndieNest/Models/` (`User`, `Game`, `Review`, `Bookmark`) | 18 `GameGenre`, `Game` vs `GameSummary`, `Review` vs `ReviewWithAuthor`, `CodingKeys` |
| **Tests** | `IndieNestTests/` (8 ไฟล์) | Unit Tests 35 เคส และวิธีจำลองฐานข้อมูลชั่วคราว |

---

## ส่วนที่ 2: คะแนนสอบปฏิบัติแก้โค้ดสด (11%)

### ข้อ 5 — คู่มือแก้โค้ดสดภายใน 10 นาที (Live Coding Cheat Sheet)

> **สูตร 3 ขั้นตอนแก้โค้ดสดให้จบใน 3–5 นาที:**  
> 1) ดูตารางด้านล่างแล้วเปิดไฟล์เป้าหมายทันที (`⌘⇧O` ใน Xcode)  
> 2) แก้เฉพาะฟังก์ชันจุดนั้น แล้วกด Build (`⌘B`) + Run (`⌘R`) / Test (`⌘U`) เช็กให้ผ่าน  
> 3) อธิบายอาจารย์ 2 ประโยค: *"แก้ที่ไฟล์ไหน/ฟังก์ชันไหน"* และ *"ทำไมผลลัพธ์ถึงเปลี่ยน"*

| โจทย์ที่มักเจอตอนสอบ | ไฟล์ & ฟังก์ชันเป้าหมาย | จุดที่แก้ & แนวทาง | คำอธิบายสั้นๆ ให้คะแนนเต็ม |
|---|---|---|---|
| **1. ปรับเงื่อนไข Hidden Gems**<br>*(เช่น เปลี่ยนจำนวนรีวิวเป็น 1–10 หรือดาวขั้นต่ำเป็น >= 4.5)* | `IndieNest/Database/DatabaseManager.swift` → `fetchHiddenGems()`<br>*(และข้อความอธิบายใน `IndieNest/Views/HiddenGems/HiddenGemsView.swift`)* | แก้ใน `HAVING COUNT(r.review_id) BETWEEN 1 AND 5 AND AVG(r.rating) >= 4.0` (เช่นเปลี่ยน `5` เป็น `10` หรือ `4.0` เป็น `4.5`) และแก้คำอธิบายบนหน้าจอให้ตรงกัน | *"เงื่อนไขคัด Hidden Gems อยู่ที่ `HAVING` ใน `fetchHiddenGems()` เพราะ `COUNT` และ `AVG` ต้องกรองหลัง `GROUP BY` ส่วน `HiddenGemsView` แสดงคำอธิบายให้ตรงกับกติกาครับ"* |
| **2. เพิ่มตัวเลือก Sort ใน Explore**<br>*(เช่น เพิ่ม "Most Reviewed" เรียงตามจำนวนรีวิวมากสุด)* | `IndieNest/Views/Explore/ExploreView.swift` → `sortOptions`<br>`IndieNest/Database/DatabaseManager.swift` → `searchGames(text:genre:sort:)` | 1) เพิ่ม `"Most Reviewed"` ใน `sortOptions`<br>2) เพิ่ม `else if sort == "Most Reviewed"` ใน `searchGames` ให้ `ORDER BY review_count DESC, avg_rating DESC` | *"เพิ่มตัวเลือกใน Picker ที่ `ExploreView` ซึ่ง `.onChange` จะส่งค่า `sort` ใหม่ไปเข้าเงื่อนไข `ORDER BY` ใน `DatabaseManager.searchGames()` ทันทีครับ"* |
| **3. เพิ่ม Validation ในฟอร์มสร้าง/แก้ไขเกม**<br>*(เช่น บังคับชื่อเกม >= 3 ตัวอักษร หรือเช็กโดเมน URL)* | `IndieNest/Profile/CreateGameView.swift` → `static func validate(title:itchURL:)`<br>*(หน้า `EditGameView.swift` เรียกใช้ฟังก์ชันเดียวกัน)* | เพิ่มเงื่อนไข `if` ใน `validate(...)` แล้ว `return` ข้อความ Error ภาษาไทย (เช่นเช็ก `title.count < 3`) และอัปเดตเคสใน `ProfileTests.swift` ถ้าจำเป็น | *"Validation ถูกแยกไว้ที่ `CreateGameView.validate` เป็น `static func` ทำให้ทั้งหน้าสร้างและหน้าแก้ไขใช้กติกาเดียวกันและ Unit Test เรียกตรวจได้ตรงๆ ครับ"* |
| **4. ปรับสี / ความโค้งการ์ด / สีป้ายประเภทเกม**<br>*(เช่น เปลี่ยนสีธีมหลักหรือเพิ่มสีหมวดเฉพาะ)* | `IndieNest/AppTheme.swift` → `primary`, `accent`, `coral`, `cardCornerRadius`, `genreTagColors(for:)` | แก้ค่ารหัส Hex สีที่ต้องการ หรือปรับ `case` ใน `switch GameGenre(rawValue: genre)` ได้จุดเดียว มีผลทันทีทั้งแอป | *"เราแยกสีและสไตล์การ์ดไว้ที่ `AppTheme.swift` จุดเดียว (Single Source of Truth) แก้ที่นี่ที่เดียวปุ่มและการ์ดทุกหน้าจะเปลี่ยนตามหมดครับ"* |
| **5. เพิ่มการแสดงผลข้อมูลในหน้ารายละเอียดเกม**<br>*(เช่น แสดงชื่อ Developer เป็นปุ่ม/Badge หรือโชว์สถานะ/URL)* | `IndieNest/Views/GameDetail/GameDetailView.swift` → `body`<br>*(ถ้าเป็นคอลัมน์ใหม่ใน DB ต้องเพิ่มใน `GameSummary` ที่ `IndieNest/Models/Game.swift` ด้วย)* | อ่านฟิลด์จาก `game` (`GameSummary`) มาสร้าง View ใหม่ใน `VStack` ของ `GameDetailView` (หรือถ้าเพิ่มคอลัมน์จาก DB ให้เพิ่มใน `Game` + `GameSummary` + `CodingKeys`) | *"หน้า `GameDetailView` รับข้อมูลจาก `GameSummary` ที่ JOIN เตรียมไว้แล้ว แค่เพิ่ม View ในส่วน `body` ก็แสดงข้อมูลเพิ่มได้ทันทีโดยไม่ต้องแก้ SQL ใหม่ครับ"* |
| **6. ปรับเกณฑ์หน้า Home Feed**<br>*(เช่น จำกัดจำนวนแสดงแค่ 10 เกม หรือเรียงตามคะแนน/สุ่ม)* | `IndieNest/Database/DatabaseManager.swift` → `fetchLatestGames()`<br>*(และ `IndieNest/Views/Feed/HomeFeedView.swift` → `loadGames()`)* | เพิ่ม `LIMIT 10` หรือแก้ `ORDER BY` ใน `fetchLatestGames()` (หรือกรองต่อใน `HomeFeedView.loadGames()`) | *"หน้า `HomeFeedView` เรียก `fetchLatestGames()` ทุกครั้งที่ `.onAppear` และ `.refreshable` ดังนั้นเมื่อปรับ SQL ในฟังก์ชันนี้หน้า Feed จะเปลี่ยนตามทันทีครับ"* |
