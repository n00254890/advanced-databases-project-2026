-- Add sample data for the database tables that you create in this file

-- Create roles
CREATE USER 'steam_user'@'%' 
IDENTIFIED BY 'userPassword1!'; 
 
CREATE USER 'steam_store_editor'@'%' 
IDENTIFIED BY 'EditorPassword1!'; 
 
CREATE USER 'steam_customer_support'@'%' 
IDENTIFIED BY 'SupportPassword1!'; 
 
CREATE USER 'steam_admin'@'%' 
IDENTIFIED BY 'AdminPassword1!'; 

-- granting permissions
GRANT 'user_role' TO 'steam_user'@'%'; 
 
GRANT 'store_editor_role' TO 'steam_store_editor'@'%'; 
 
GRANT 'customer_support_role' TO 'steam_customer_support'@'%'; 
 
GRANT 'database_admin_role' TO 'steam_admin'@'%'; 

-- activate role when user logs in
SET DEFAULT ROLE 'user_role'
TO 'steam_user'@'%';

SET DEFAULT ROLE 'store_editor_role'
TO 'steam_store_editor'@'%';

SET DEFAULT ROLE 'customer_support_role'
TO 'steam_customer_support'@'%';

SET DEFAULT ROLE 'database_admin_role'
TO 'steam_admin'@'%';

-- Seed Users
INSERT INTO users ( 
    first_name, 
    last_name, 
    email, 
    password, 
    date_of_birth, 
    bio, 
    profile_image, 
    username 
) 
VALUES 
( 
    'George', 'Lipceanu', 'George.L@gmail.com', 
    'PASSWORD1!', '2001-04-12', 
    'Big fan of Csgo.', 
    NULL, 'Georgey' 
), 
( 
    'Sarah', 'Kelly', 'sarah.kelly@icloud.com', 
    'PASSWORD2!', '1999-08-23', 
    'I enjoy indie games and cozy games.', 
    NULL, 'sarahk' 
), 
( 
    'Daniel', 'Byrne', 'daniel.byrne@yahoo.co.uk', 
    'PASSWORD3!', '2002-01-15', 
    'Competitive gamer who loves FPS games.', 
    NULL, 'danbyrne' 
), 
( 
    'Emily', 'Ryan', 'emily.ryan@hotmail.com', 
    'PASSWORD4!', '2000-11-05', 
    'Usually playing simulation and strategy games.', 
    NULL, 'emilyr' 
), 
( 
    'Michael', 'Walsh', 'michael.walsh@icloud.com', 
    'PASSWORD5!', '1998-06-30', 
    'Achievement hunter and completionist.', 
    NULL, 'mwalsh' 
), 
( 
    'Aoife', 'kilbride', 'aoife.Kilbride@gmail.com', 
    'PASSWORD6!', '2003-03-19', 
    'Love multiplayer games with friends.', 
    NULL, 'aoifeKil' 
), 
( 
    'Jack', 'OBrien', 'jack.obrien@gmail.com', 
    'PASSWORD7!', '2001-09-27', 
    'Mostly play racing and sports games.', 
    NULL, 'jackob' 
), 
( 
    'Grace', 'McCarthy', 'grace.mccarthy@icloud.com', 
    'PASSWORD8!', '2000-02-14', 
    'Enjoy story-driven games and RPGs.', 
    NULL, 'gracem' 
), 
( 
    'Conor', 'Fitzgerald', 'conor.fitzgerald@outlook.com', 
    'PASSWORD9!', '1997-12-08', 
    'Strategy games are my favourite.', 
    NULL, 'conorf' 
), 
( 
    'Lucy', 'Kennedy', 'lucy.kennedy@gmail.com', 
    'PASSWORD10!', '2002-07-21', 
    'Casual gamer who loves exploring new games.', 
    NULL, 'lucyk' 
);

-- Seed Library
INSERT INTO library (user_id) 
VALUES 
(1), 
(2), 
(3), 
(4), 
(5), 
(6), 
(7), 
(8), 
(9), 
(10); 

--Seed Wallet
INSERT INTO wallet (user_id, balance, currency) 
VALUES 
(1, 50.00, 'EUR'), 
(2, 25.00, 'USD'), 
(3, 100.00, 'EUR'), 
(4, 15.50, 'EUR'), 
(5, 75.00, 'CAD'), 
(6, 40.00, 'EUR'), 
(7, 10.00, 'AUD'), 
(8, 120.00, 'EUR'), 
(9, 60.00, 'USD'), 
(10, 35.00, 'EUR'); 

--Seed Friend Requests
INSERT INTO friend_request (sender_id, recipient_id,`status`)
VALUES
(1, 4, 'pending'),
(1, 6, 'pending'),
(1, 7, 'pending');


--Seed Friends
INSERT INTO friends (user_id_1, user_id_2) 
VALUES 
(1, 2), 
(1, 3), 
(1, 5), 
(2, 3), 
(2, 4), 
(2, 6), 
(3, 5), 
(3, 7), 
(4, 5), 
(4, 8), 
(5, 6), 
(5, 9), 
(6, 7), 
(7, 8), 
(9, 10); 

--Seed Wishlist
INSERT INTO wishlist (user_id) 
VALUES 
(1), (2), (3), (4), (5), 
(6), (7), (8), (9), (10); 

--Seed Library_game
INSERT INTO library_game (library_id, game_id, purchase_price, purchase_date) 

VALUES 

(1, 603750, 0.99, '2026-01-10 14:30:00'), 
(1, 866510, 1.99, '2026-02-12 16:20:00'), 
(1, 525480, 39.99, '2026-03-05 19:00:00'), 

(2, 1240480, 11.99, '2026-01-15 12:00:00'), 
(2, 759000, 4.99, '2026-02-20 18:30:00'), 
(2, 1059220, 29.99, '2026-03-11 20:15:00'), 

(3, 439550, 4.99, '2026-01-18 15:00:00'), 
(3, 2243560, 0.49, '2026-02-22 17:45:00'), 
(3, 1473350, 6.99, '2026-03-14 21:00:00'), 

(4, 3001730, 6.99, '2026-01-21 13:30:00'), 
(4, 3706160, 4.99, '2026-02-25 16:00:00'), 
(4, 3037930, 2.99, '2026-03-17 19:30:00'), 

(5, 1130620, 4.99, '2026-01-25 11:00:00'), 
(5, 1400290, 7.99, '2026-02-28 14:45:00'), 
(5, 1185160, 2.39, '2026-03-20 20:00:00'), 
  
(6, 2716110, 5.99, '2026-01-28 12:30:00'), 
(6, 1306620, 2.99, '2026-03-01 18:00:00'), 
(6, 1611490, 2.39, '2026-03-22 21:30:00'), 

(7, 2367230, 6.39, '2026-02-01 15:30:00'), 
(7, 1147960, 2.99, '2026-03-04 17:00:00'), 
(7, 603750, 0.99, '2026-03-25 19:45:00'), 

(8, 866510, 1.99, '2026-02-04 13:00:00'), 
(8, 525480, 49.99, '2026-03-07 16:30:00'), 
(8, 759000, 4.99, '2026-03-28 20:30:00'), 

(9, 1059220, 29.99, '2026-02-07 14:00:00'), 
(9, 1473350, 6.99, '2026-03-10 18:45:00'), 
(9, 3001730, 2.00, '2026-03-30 21:15:00'), 

(10, 2243560, 0.49, '2026-02-10 12:15:00'), 
(10, 1130620, 4.99, '2026-03-13 17:30:00'), 
(10, 2716110, 5.99, '2026-04-02 19:00:00'); 
 
--Seed Wishlist_Game
INSERT INTO wishlist_game (wishlist_id, game_id, position, date_added) 
VALUES 
 
(2, 603750, 1, '2026-04-01'), 
 
(3, 525480, 1, '2026-04-02'), 
(3, 1185160, 2, '2026-04-04'), 
 
(4, 1059220, 1, '2026-04-01'), 
(4, 1611490, 2, '2026-04-05'), 
(4, 1473350, 3, '2026-04-07'), 
(4, 759000, 4, '2026-04-09'), 
 
(6, 439550, 1, '2026-04-01'), 
(6, 3001730, 2, '2026-04-07'), 
(6, 2243560, 3, '2026-04-10'), 
 
(7, 1306620, 1, '2026-04-03'), 
(7, 1400290, 2, '2026-04-08'), 
(7, 2367230, 3, '2026-04-09'), 
(7, 3706160, 4, '2026-04-11'), 
(7, 1147960, 5, '2026-04-12'), 
 
(8, 866510, 1, '2026-04-04'), 
 
(10, 1059220, 1, '2026-04-05'), 
(10, 759000, 2, '2026-04-11'), 
(10, 2716110, 3, '2026-04-13'); 
 
--Seed user_game_tag
INSERT INTO user_game_tag (user_id, game_id, tag_id)
VALUES
(1, 603750, 17),
(1, 525480, 19),
(1, 866510, 23),

(2, 1240480, 23),
(2, 759000, 4),
(2, 1059220, 17),

(3, 439550, 23),
(3, 2243560, 8),
(3, 1473350, 17),

(4, 3001730, 17),
(4, 3706160, 4),
(4, 3037930, 8),

(5, 1130620, 23),
(5, 1400290, 17),
(5, 1185160, 8),

(6, 2716110, 17),
(6, 1306620, 23),
(6, 1611490, 4),

(7, 2367230, 8),
(7, 1147960, 23),
(7, 603750, 17),

(8, 866510, 4),
(8, 525480, 19),
(8, 759000, 23),

(9, 1059220, 17),
(9, 1473350, 23),
(9, 3001730, 4),

(10, 2243560, 8),
(10, 1130620, 23),
(10, 2716110, 17);

--Seed session
INSERT INTO session (user_id, game_id, start_time, end_time)
VALUES
(1, 603750, '2026-04-10 18:00:00', '2026-04-10 20:30:00'),
(1, 525480, '2026-04-12 19:00:00', '2026-04-12 22:00:00'),

(2, 1240480, '2026-04-11 17:00:00', '2026-04-11 19:00:00'),
(2, 759000, '2026-04-13 18:30:00', '2026-04-13 20:00:00'),

(3, 439550, '2026-04-10 14:00:00', '2026-04-10 16:30:00'),
(3, 1473350, '2026-04-14 19:00:00', '2026-04-14 21:30:00'),

(4, 3001730, '2026-04-12 16:00:00', '2026-04-12 18:00:00'),
(4, 3037930, '2026-04-15 20:00:00', '2026-04-15 21:30:00'),

(5, 1130620, '2026-04-11 18:00:00', '2026-04-11 20:00:00'),
(5, 1400290, '2026-04-16 19:00:00', '2026-04-16 22:00:00'),

(6, 2716110, '2026-04-12 15:00:00', '2026-04-12 17:00:00'),
(6, 1611490, '2026-04-17 18:00:00', '2026-04-17 20:30:00'),

(7, 2367230, '2026-04-13 17:00:00', '2026-04-13 19:30:00'),
(7, 1147960, '2026-04-18 20:00:00', '2026-04-18 22:00:00'),

(8, 866510, '2026-04-14 16:00:00', '2026-04-14 18:00:00'),
(8, 525480, '2026-04-19 19:00:00', '2026-04-19 22:00:00'),

(9, 1059220, '2026-04-15 18:00:00', '2026-04-15 20:30:00'),
(9, 1473350, '2026-04-20 19:00:00', '2026-04-20 21:00:00'),

(10, 2243560, '2026-04-16 17:00:00', '2026-04-16 19:00:00'),
(10, 2716110, '2026-04-21 20:00:00', '2026-04-21 22:30:00');

--Seed review_comment
INSERT INTO review_comment (review_id, user_id, comment_text)
VALUES
(1, 2, 'Great review, I completely agree!'),
(1, 3, 'I really enjoyed this game too.'),
(2, 4, 'I had a similar experience.'),

--Seed review_vote
INSERT INTO review_vote (review_id, user_id, vote) 
VALUES 
(1, 2, 'helpful'), 
(2, 3, 'helpful'), 
(3, 1, 'helpful'), 
(4, 3, 'unhelpful'), 
(5, 1, 'helpful'), 
(6, 2, 'helpful'), 
(7, 1, 'unhelpful'), 
(8, 2, 'helpful'), 
(9, 1, 'helpful'), 
(10, 2, 'unhelpful'), 
(11, 1, 'helpful'), 
(12, 2, 'unhelpful'), 
(13, 1, 'helpful'), 
(14, 2, 'helpful'), 
(15, 1, 'helpful'), 
(16, 2, 'helpful'), 
(17, 1, 'unhelpful'), 
(18, 2, 'helpful'), 
(19, 1, 'helpful'), 
(20, 2, 'unhelpful');

--Seed game_discount
INSERT INTO game_discount
    (game_id, discount_percentage, start_date, end_date)
VALUES
-- ACTIVE DISCOUNTS
(10, 25.00, DATE_SUB(NOW(), INTERVAL 2 DAY),
    DATE_ADD(NOW(), INTERVAL 5 DAY)),

(20, 50.00, DATE_SUB(NOW(), INTERVAL 1 DAY),
    DATE_ADD(NOW(), INTERVAL 6 DAY)),

(30, 30.00, DATE_SUB(NOW(), INTERVAL 3 DAY),
    DATE_ADD(NOW(), INTERVAL 4 DAY)),

(50, 75.00, DATE_SUB(NOW(), INTERVAL 1 DAY),
    DATE_ADD(NOW(), INTERVAL 3 DAY)),

(70, 40.00, DATE_SUB(NOW(), INTERVAL 2 DAY),
    DATE_ADD(NOW(), INTERVAL 7 DAY)),
    
(80, 20.00, DATE_SUB(NOW(), INTERVAL 30 DAY),
    DATE_SUB(NOW(), INTERVAL 5 DAY));