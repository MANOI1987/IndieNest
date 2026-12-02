# IndieNest – แผนแบ่งงาน

| คน | GitHub | ดูแล |
|---|---|---|
| Chakawee | @MANOI1987 | ข้อมูล + บัญชีผู้ใช้ (Database, Login/Register, Profile, Bookmarks) |
| โดจิ | @dojizaza | หน้าจอค้นหาและดูเกม (เมนูหลัก, Feed, Game Details, Explore, Hidden Gems) |

งานแต่ละชิ้นเปิดเป็น **Issue** ใน GitHub แล้ว ดูได้ที่แท็บ Issues และจัดลำดับด้วย **Milestone** (ช่วงที่ 1–4)

## ลำดับการทำงาน

```
ช่วงที่ 1  Chakawee: Database ⭐            โดจิ: เมนูหลัก (TabView) ⭐ + GameCardView
           (ทำพร้อมกันได้ โดจิใช้ข้อมูลปลอมไปก่อน)
               │  merge Database เข้า main ก่อน → โดจิ Pull ไปใช้
ช่วงที่ 2  Chakawee: Login/Register + Profile   โดจิ: Home Feed + Game Details
ช่วงที่ 3  Chakawee: Bookmarks               โดจิ: Explore + Hidden Gems
ช่วงที่ 4  ทดสอบด้วยกันด้วย test.db แล้วแก้บั๊ก
```

## ข้อตกลง

1. **Chakawee เป็นเจ้าของ `DatabaseManager.swift` คนเดียว** ถ้าโดจิต้องการฟังก์ชันเพิ่ม ให้เปิด Issue หรือบอกในกลุ่ม
2. **โดจิเป็นเจ้าของ `GameCardView.swift`** หน้าอื่นเรียกใช้ได้ แต่ไม่แก้ไฟล์นี้
3. **ฐานข้อมูลแก้ผ่านไฟล์ SQL เท่านั้น** (`database/sqlite/schema.sql`, `test_data.sql`) อย่าแก้ `.db` ใน DBeaver ตรงๆ
4. **ทำงานบน branch ของตัวเอง** แล้วรวมเข้า `main` ผ่าน Pull Request
5. **Pull ก่อนเริ่มงาน, Build ให้ผ่าน (⌘B) ก่อน Push** และ merge เร็วๆ เพื่อไม่ให้ `project.pbxproj` ชนกัน

## ฟังก์ชันใน DatabaseManager (ตกลงชื่อไว้ก่อน)

| ฟังก์ชัน | ใช้ในหน้า | คนเรียกใช้ |
|---|---|---|
| `fetchLatestGames()` | Home Feed | โดจิ |
| `searchGames(text:genre:sort:)` | Explore | โดจิ |
| `fetchHiddenGems()` | Hidden Gems | โดจิ |
| `fetchGame(id:)`, `fetchReviews(gameId:)` | Game Details | โดจิ |
| `saveReview(...)`, `toggleBookmark(...)`, `isBookmarked(...)` | Game Details | โดจิ |
| `login(...)`, `register(...)` | Login / Register | Chakawee |
| `createGame(...)`, `deleteGame(id:)`, `fetchGames(developerId:)` | My Games | Chakawee |
| `fetchBookmarkedGames(userId:)` | Bookmarks | Chakawee |

## เสร็จเมื่อ
ล็อกอินด้วย `player1` แล้วดู Feed → เปิดเกม → รีวิว → Bookmark ได้ และล็อกอินด้วย `dev1` แล้วสร้างเกมใหม่ได้ เกมใหม่ต้องขึ้นใน Feed ทันที
