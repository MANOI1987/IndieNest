-- =====================================================================
--  IndieNest – ข้อมูลสำหรับทดสอบ (ใช้กับ test.db)
--  ตั้งชื่อให้อ่านง่าย: player1-6 = ผู้เล่น, dev1-2 = ผู้พัฒนา
--  รหัสผ่านทุกคนคือ test1234 (เก็บเป็น SHA-256 hash แบบที่แอปใช้ตอน login)
-- =====================================================================
PRAGMA foreign_keys = ON;

-- ---------------------------------------------------------------------
-- users  (user_id 1-6 = player, 7-8 = developer)
-- ---------------------------------------------------------------------
INSERT INTO users (user_id, username, email, password, role) VALUES
  (1, 'player1', 'player1@test.com', '937e8d5fbb48bd4949536cd65b8d35c426b80d2f830c5c308e2cdec422ae2244', 'player'),
  (2, 'player2', 'player2@test.com', '937e8d5fbb48bd4949536cd65b8d35c426b80d2f830c5c308e2cdec422ae2244', 'player'),
  (3, 'player3', 'player3@test.com', '937e8d5fbb48bd4949536cd65b8d35c426b80d2f830c5c308e2cdec422ae2244', 'player'),
  (4, 'player4', 'player4@test.com', '937e8d5fbb48bd4949536cd65b8d35c426b80d2f830c5c308e2cdec422ae2244', 'player'),
  (5, 'player5', 'player5@test.com', '937e8d5fbb48bd4949536cd65b8d35c426b80d2f830c5c308e2cdec422ae2244', 'player'),
  (6, 'player6', 'player6@test.com', '937e8d5fbb48bd4949536cd65b8d35c426b80d2f830c5c308e2cdec422ae2244', 'player'),
  (7, 'dev1',    'dev1@test.com',    '937e8d5fbb48bd4949536cd65b8d35c426b80d2f830c5c308e2cdec422ae2244', 'developer'),
  (8, 'dev2',    'dev2@test.com',    '937e8d5fbb48bd4949536cd65b8d35c426b80d2f830c5c308e2cdec422ae2244', 'developer');

-- ---------------------------------------------------------------------
-- games  (ชื่อเกม = ประเภท + Game เพื่อให้เห็นทันทีว่าเป็นเกมอะไร)
-- ---------------------------------------------------------------------
INSERT INTO games (game_id, user_id, title, genre, cover_url, itch_url, created_at) VALUES
  (1, 7, 'Horror Game',    'Horror',    'https://test.com/cover/horror.png',    'https://test.itch.io/horror-game',    '2026-12-01 09:00:00'),
  (2, 7, 'Puzzle Game',    'Puzzle',    'https://test.com/cover/puzzle.png',    'https://test.itch.io/puzzle-game',    '2026-12-01 10:00:00'),
  (3, 8, 'Adventure Game', 'Adventure', 'https://test.com/cover/adventure.png', 'https://test.itch.io/adventure-game', '2026-12-01 11:00:00'),
  (4, 8, 'Action Game',    'Action',    'https://test.com/cover/action.png',    'https://test.itch.io/action-game',    '2026-12-01 12:00:00'),
  (5, 8, 'Other Game',     'Other',     'https://test.com/cover/other.png',     'https://test.itch.io/other-game',     '2026-12-01 13:00:00');

-- ---------------------------------------------------------------------
-- reviews  (จัดให้ครบทุกกรณีที่ต้องทดสอบ)
--   Horror Game    : 6 รีวิว เฉลี่ย 4.5  → เกมดัง (ไม่ใช่ Hidden Gem เพราะรีวิวเกิน 5)
--   Puzzle Game    : 2 รีวิว เฉลี่ย 4.5  → Hidden Gem
--   Adventure Game : 1 รีวิว ได้ 2 ดาว  → คะแนนต่ำ
--   Action Game    : 0 รีวิว            → เกมใหม่ ยังไม่มีคนรีวิว
--   Other Game     : 3 รีวิว เฉลี่ย 4.0  → Hidden Gem
-- ---------------------------------------------------------------------
INSERT INTO reviews (game_id, user_id, rating, comment) VALUES
  (1, 1, 5, 'หลอนมาก'),
  (1, 2, 5, 'สนุกมาก'),
  (1, 3, 4, 'ดี'),
  (1, 4, 4, 'ดี'),
  (1, 5, 5, 'สนุกมาก'),
  (1, 6, 4, 'ดี'),
  (2, 1, 5, 'ปริศนาสนุก'),
  (2, 2, 4, 'ดี'),
  (3, 3, 2, 'น่าเบื่อ'),
  (5, 1, 4, 'ดี'),
  (5, 4, 4, 'ดี'),
  (5, 5, 4, 'ดี');

-- ---------------------------------------------------------------------
-- bookmarks
--   player1 บันทึก 2 เกม, player2 บันทึก 1 เกม, player3 ไม่ได้บันทึกเลย
-- ---------------------------------------------------------------------
INSERT INTO bookmarks (user_id, game_id) VALUES
  (1, 1),
  (1, 2),
  (2, 4);
