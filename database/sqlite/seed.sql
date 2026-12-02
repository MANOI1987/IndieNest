-- =====================================================================
--  IndieNest (MVP) – ข้อมูลตัวอย่าง สำหรับ SQLite (รันหลัง sqlite/schema.sql)
--  password ด้านล่างเป็นค่าสมมติสำหรับทดสอบเท่านั้น
-- =====================================================================

-- user_id: 1-2 = player, 3-4 = developer
INSERT INTO users (username, email, password, role) VALUES
  ('player_one',  'player1@example.com', 'test-hash-player1', 'player'),
  ('player_two',  'player2@example.com', 'test-hash-player2', 'player'),
  ('pixel_dev',   'dev1@example.com',    'test-hash-dev1',    'developer'),
  ('moon_studio', 'dev2@example.com',    'test-hash-dev2',    'developer');

-- game_id: 1-4
INSERT INTO games (user_id, title, genre, cover_url, itch_url) VALUES
  (3, 'Midnight Hallway', 'Horror',    'https://example.com/covers/1.png', 'https://example.itch.io/midnight-hallway'),
  (3, 'Block Logic',      'Puzzle',    'https://example.com/covers/2.png', 'https://example.itch.io/block-logic'),
  (4, 'Lantern Voyage',   'Adventure', 'https://example.com/covers/3.png', 'https://example.itch.io/lantern-voyage'),
  (4, 'Neon Dash',        'Action',    'https://example.com/covers/4.png', 'https://example.itch.io/neon-dash');

INSERT INTO reviews (game_id, user_id, rating, comment) VALUES
  (1, 1, 5, 'หลอนมาก บรรยากาศดี'),
  (1, 2, 4, 'สนุก แต่สั้นไปหน่อย'),
  (2, 1, 3, 'ปริศนาบางด่านยากเกิน'),
  (3, 2, 5, 'ภาพสวย เพลงเพราะ');

INSERT INTO bookmarks (user_id, game_id) VALUES
  (1, 1), (1, 3), (2, 4);
