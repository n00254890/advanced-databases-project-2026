
-- QUERIES 

-- 1 create user account (not used a I have stored procedure)
-- START TRANSACTION; 
 
-- INSERT INTO users ( 
--     first_name, 
--     last_name, 
--     email, 
--     password, 
--     date_of_birth,
--     bio,
--     profile_image,
--     username 
-- ) 
-- VALUES ( 
--     'Blair', 'Ahgren', 'Blair@gmail.com', 'PASSWORD11!', '2003-04-02', 'I love playing all games', NULL,'BlairGames'
-- ); 
 
-- SET @user_id = LAST_INSERT_ID(); 
 
-- INSERT INTO wallet ( 
--     user_id, 
--     balance, 
--     currency 
-- ) 
-- VALUES ( 
--     @user_id, 
--     0.00, 
--     'EUR' 
-- ); 
 
-- INSERT INTO library (user_id) 
-- VALUES (@user_id); 
 
-- INSERT INTO wishlist (user_id) 
-- VALUES (@user_id); 
 
-- COMMIT; 

--2 See profile information, users games and friends
SELECT 
    u.id, 
    u.username, 
    u.first_name, 
    u.last_name, 
    u.bio, 
    u.profile_image, 
    u.join_date, 
    w.balance, 
    w.currency, 
 
    (SELECT COUNT(*) 
     FROM library_game lg 
     JOIN library l ON lg.library_id = l.id 
     WHERE l.user_id = u.id) AS games_owned, 
 
    (SELECT COUNT(*) 
     FROM friends f 
     WHERE f.user_id_1 = u.id 
        OR f.user_id_2 = u.id) AS friends_count 
 
FROM users u 
LEFT JOIN wallet w ON u.id = w.user_id 
WHERE u.id = 2; 

--3 Get a users purchase history
SELECT 
    g.id, 
    g.title, 
    lg.purchase_price, 
    lg.purchase_date 
FROM library_game lg 
JOIN library l ON lg.library_id = l.id 
JOIN game g ON lg.game_id = g.id 
WHERE l.user_id = 4
ORDER BY lg.purchase_date DESC;

--4 List a users game history
SELECT 
    g.id, 
    g.title, 
    g.header_image, 
    lg.purchase_date, 
 
    COALESCE( 
        SUM(TIMESTAMPDIFF(SECOND, s.start_time, s.end_time)) / 3600, 
        0 
    ) AS total_hours, 
 
    MAX(s.start_time) AS last_played 
 
FROM library_game lg 
 
JOIN library l ON lg.library_id = l.id 
JOIN game g ON lg.game_id = g.id 
 
LEFT JOIN session s 
    ON s.game_id = g.id 
    AND s.user_id = l.user_id 
    AND s.end_time IS NOT NULL 
 
WHERE l.user_id = 3
 
GROUP BY 
    g.id, 
    g.title, 
    g.header_image, 
    lg.purchase_date 
 
ORDER BY total_hours DESC; 

--5 Get a users wishlist
SELECT 
    g.id, 
    g.title, 
    g.description, 
    gp.original_price,
    gp.discount_percentage,
    gp.current_price,
    g.header_image, 
    wg.position, 
    wg.date_added 
FROM wishlist_game wg 
 
JOIN wishlist w ON wg.wishlist_id = w.id 
JOIN game g ON wg.game_id = g.id 
JOIN game_prices_view gp ON g.id = gp.game_id
 
WHERE w.user_id = 6 
 
ORDER BY wg.position ASC;

-- 6 Count each users friends
SELECT
    u.id,
    u.username,
    COUNT(f.id) AS total_friends
FROM users u
LEFT JOIN friends f
    ON u.id = f.user_id_1
    OR u.id = f.user_id_2
GROUP BY u.id, u.username
ORDER BY u.id;

--7 list a users friends list
SELECT 
    u.id, 
    u.username, 
    u.profile_image, 
    f.friends_since 
 
FROM friends f 
 
JOIN users u 
    ON u.id = CASE 
        WHEN f.user_id_1 = 1 THEN f.user_id_2 
        ELSE f.user_id_1 
    END 
 
WHERE f.user_id_1 = 1
OR f.user_id_2 = 1
ORDER BY u.username ASC;

-- 8 Check how many games user has wishlisted
SELECT
    u.username,
    COUNT(wg.game_id) AS total_wishlist_games
FROM users u
LEFT JOIN wishlist w ON u.id = w.user_id
LEFT JOIN wishlist_game wg ON w.id = wg.wishlist_id
GROUP BY u.id, u.username
ORDER BY u.id;

--9 list a games reviews
SELECT 
    r.id, 
    u.username, 
    r.recommended, 
    r.comment, 
    r.date_created 
FROM reviews r 
 
JOIN users u ON r.user_id = u.id 
WHERE r.game_id = 603750 
ORDER BY r.date_created DESC; 

-- 10 search a game by its title
SELECT
    g.id,
    g.title,
    g.description,
    g.release_date,
    gp.original_price,
    gp.discount_percentage,
    gp.current_price,
    g.header_image

FROM game g
JOIN game_prices_view gp
ON g.id = gp.game_id

WHERE REGEXP_REPLACE(LOWER(g.title), '[^a-z0-9]', '')
LIKE CONCAT('%',REGEXP_REPLACE(LOWER('Counter-Strike'), '[^a-z0-9]', ''),'%'
)
ORDER BY g.title ASC;

-- 11 browse the most popular game by tag
SELECT
    g.id,
    g.title,
    g.description,
    g.release_date,
    gp.original_price,
    gp.discount_percentage,
    gp.current_price,
    t.name AS tag,
    COUNT(DISTINCT ugt.user_id) AS tag_votes
FROM game g

JOIN game_prices_view gp
    ON g.id = gp.game_id
JOIN user_game_tag ugt
    ON g.id = ugt.game_id
JOIN tag t
    ON ugt.tag_id = t.id
WHERE t.name = 'Action'

GROUP BY
    g.id,
    g.title,
    g.description,
    g.release_date,
    gp.original_price,
    gp.discount_percentage,
    gp.current_price,
    t.name
ORDER BY tag_votes DESC, g.title ASC

LIMIT 20;

-- 12 Number of people who own a game and hours played
SELECT 
    g.id, 
    g.title, 
 
    (SELECT COUNT(*) 
     FROM library_game lg 
     JOIN library l ON lg.library_id = l.id 
     WHERE lg.game_id = g.id) AS owners, 
 
    (SELECT COALESCE( 
        SUM( 
            TIMESTAMPDIFF( 
                SECOND, 
                s.start_time, 
                COALESCE(s.end_time, NOW()) 
            ) 
        ) / 3600, 
        0 
    ) 
    FROM session s 
    WHERE s.game_id = g.id) AS total_hours_played 
 
FROM game g 
 
WHERE g.id = 525480; 

-- 13 number of reviews and percentage recommended
SELECT 
    g.id, 
    g.title, 
 
    (SELECT COUNT(*) 
     FROM reviews r 
     WHERE r.game_id = g.id) AS total_reviews, 
 
    (SELECT COALESCE( 
        AVG(r.recommended = 1) * 100, 
        0 
    ) 
    FROM reviews r 
    WHERE r.game_id = g.id) AS recommendation_percentage 
 
FROM game g 
 
WHERE g.id = 525480; 

--STORED PROCEDURES

--1 Create user account
DELIMITER // 
CREATE PROCEDURE CreateUser( 
    IN p_first_name VARCHAR(100), 
    IN p_last_name VARCHAR(100), 
    IN p_email VARCHAR(255), 
    IN p_password VARCHAR(255), 
    IN p_dob DATE, 
    IN p_username VARCHAR(50) 
) 

BEGIN 

    DECLARE v_user_id BIGINT UNSIGNED; 
    DECLARE EXIT HANDLER FOR SQLEXCEPTION 

    BEGIN 
        ROLLBACK; 
        RESIGNAL; 
    END; 

    START TRANSACTION; 
    INSERT INTO users (
        first_name, 
        last_name, 
        email, 
        password, 
        date_of_birth, 
        username 
    ) 

    VALUES ( 
        p_first_name, 
        p_last_name, 
        p_email, 
        p_password, 
        p_dob, 
        p_username 
    ); 

    SET v_user_id = LAST_INSERT_ID(); 

    INSERT INTO wallet ( 
        user_id, 
        balance, 
        currency 

    ) 

    VALUES ( 
        v_user_id, 
        0.00, 
        'EUR' 
    ); 

    INSERT INTO library (user_id) 
    VALUES (v_user_id); 

    INSERT INTO wishlist (user_id) 
    VALUES (v_user_id); 

    COMMIT; 
    
END //
DELIMITER ;

--2 Add funds to wallet

DELIMITER //  

CREATE PROCEDURE AddWalletFunds(  

    IN p_user_id BIGINT UNSIGNED,  
    IN p_amount DECIMAL(10,2)  

)  

BEGIN  

    IF p_amount <= 0 THEN  
        SIGNAL SQLSTATE '45000'  
        SET MESSAGE_TEXT = 'Deposit amount must be greater than zero';  

    END IF;  

    UPDATE wallet  
    SET balance = balance + p_amount  
    WHERE user_id = p_user_id;  
    IF ROW_COUNT() = 0 THEN  
        SIGNAL SQLSTATE '45000'  
        SET MESSAGE_TEXT = 'Wallet not found';  

    END IF; 

END // 
DELIMITER ;

--3 Purchase a game
DELIMITER //

CREATE PROCEDURE PurchaseGame(
    IN p_user_id BIGINT UNSIGNED,
    IN p_game_id BIGINT UNSIGNED
)
BEGIN
    DECLARE v_balance DECIMAL(10,2);
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_library_id BIGINT UNSIGNED;
    DECLARE v_game_exists INT DEFAULT 0;
    DECLARE v_wallet_exists INT DEFAULT 0;
    DECLARE v_price_exists INT DEFAULT 0;
    DECLARE v_library_exists INT DEFAULT 0;
    DECLARE v_owned INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    -- Check that the game exists
    SELECT COUNT(*)
    INTO v_game_exists
    FROM game
    WHERE id = p_game_id;

    IF v_game_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Game does not exist';
    END IF;

    -- Check that the user has a wallet
    SELECT COUNT(*)
    INTO v_wallet_exists
    FROM wallet
    WHERE user_id = p_user_id;

    IF v_wallet_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User wallet not found';
    END IF;

    -- Lock the wallet row while checking and updating its balance
    SELECT balance
    INTO v_balance
    FROM wallet
    WHERE user_id = p_user_id
    FOR UPDATE;

    -- Check that the game has a price
    SELECT COUNT(*)
    INTO v_price_exists
    FROM game_prices_view
    WHERE game_id = p_game_id;

    IF v_price_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Game price not found';
    END IF;

    SELECT current_price
    INTO v_price
    FROM game_prices_view
    WHERE game_id = p_game_id;

    -- Check that the user has a library
    SELECT COUNT(*)
    INTO v_library_exists
    FROM library
    WHERE user_id = p_user_id;

    IF v_library_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User library not found';
    END IF;

    -- Check whether the user already owns the game
    SELECT COUNT(*)
    INTO v_owned
    FROM library_game lg
    JOIN library l ON lg.library_id = l.id
    WHERE l.user_id = p_user_id
      AND lg.game_id = p_game_id;

    IF v_owned > 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'User already owns this game';
    END IF;

    -- Check that the user has enough funds
    IF v_balance < v_price THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient wallet funds';
    END IF;

    -- Deduct the purchase price
    UPDATE wallet
    SET balance = balance - v_price
    WHERE user_id = p_user_id;

    -- Get the user's library ID
    SELECT id
    INTO v_library_id
    FROM library
    WHERE user_id = p_user_id
    LIMIT 1;

    -- Add the game to the user's library
    INSERT INTO library_game (
        library_id,
        game_id,
        purchase_price
    )
    VALUES (
        v_library_id,
        p_game_id,
        v_price
    );

    -- Remove the game from the user's wishlist
    DELETE wg
    FROM wishlist_game wg
    JOIN wishlist w ON wg.wishlist_id = w.id
    WHERE w.user_id = p_user_id
      AND wg.game_id = p_game_id;

    COMMIT;
END //

DELIMITER ;

--4 Start playing a game

DELIMITER //  

CREATE PROCEDURE StartGame(  

    IN p_user_id BIGINT UNSIGNED,  
    IN p_game_id BIGINT UNSIGNED  
)  

BEGIN  

    DECLARE v_owned INT DEFAULT 0;  
    DECLARE v_active INT DEFAULT 0;  

    SELECT COUNT(*)  

    INTO v_owned  
    FROM library_game lg  
    JOIN library l ON lg.library_id = l.id  
    WHERE l.user_id = p_user_id  
    AND lg.game_id = p_game_id;  

    IF v_owned = 0 THEN  
        SIGNAL SQLSTATE '45000'  
        SET MESSAGE_TEXT = 'User does not own this game';  
    END IF;  

    SELECT COUNT(*)  
    INTO v_active  

    FROM session  
    WHERE user_id = p_user_id  
    AND game_id = p_game_id  
    AND end_time IS NULL; 

    IF v_active > 0 THEN  
        SIGNAL SQLSTATE '45000'  
        SET MESSAGE_TEXT = 'Game already has an active session';  
    END IF;  

    INSERT INTO session (  
        user_id,  
        game_id,  
        start_time  
    )  

    VALUES (  
        p_user_id,  
        p_game_id,  
        NOW()  
    );  

END // 

DELIMITER ; 

--5 Stop playing a game
DELIMITER // 

CREATE PROCEDURE StopGame( 
    IN p_user_id BIGINT UNSIGNED, 
    IN p_game_id BIGINT UNSIGNED 
)

BEGIN 

    UPDATE session 
    SET end_time = NOW() 
    WHERE user_id = p_user_id 
    AND game_id = p_game_id 
    AND end_time IS NULL; 
    
    IF ROW_COUNT() = 0 THEN 
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'No active game session found'; 
    END IF; 

END //

DELIMITER ;

--6 Send a friend request
DELIMITER // 

CREATE PROCEDURE SendFriendRequest( 
    IN p_sender_id BIGINT UNSIGNED, 
    IN p_recipient_id BIGINT UNSIGNED 
) 

BEGIN 
    IF p_sender_id = p_recipient_id THEN 
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'You cannot send a friend request to yourself'; 
    END IF; 

       IF EXISTS (
        SELECT 1
        FROM friends
        WHERE (
            user_id_1 = p_sender_id
            AND user_id_2 = p_recipient_id
        )
        OR (
            user_id_1 = p_recipient_id
            AND user_id_2 = p_sender_id
        )

    )
     THEN 
      
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Users are already friends'; 
    END IF; 

    IF EXISTS (
        SELECT 1
        FROM friend_request
        WHERE status = 'pending'
        AND (
            (
                sender_id = p_sender_id
                AND recipient_id = p_recipient_id
            )
            OR (
                sender_id = p_recipient_id
                AND recipient_id = p_sender_id
            )
        )
        )
    THEN 
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'A pending friend request already exists'; 
    END IF; 

    INSERT INTO friend_request ( 
        sender_id, 
        recipient_id, 
        status 
    ) 

    VALUES ( 
        p_sender_id, 
        p_recipient_id, 
        'pending' 
    ); 

END // 
DELIMITER ;

--7 Accept or decline a friend request

DELIMITER //  

CREATE PROCEDURE RespondToFriendRequest(  
    IN p_request_id BIGINT UNSIGNED,  
    IN p_user_id BIGINT UNSIGNED,  
    IN p_response VARCHAR(10)  
)  

BEGIN  

    DECLARE v_sender_id BIGINT UNSIGNED;  
    DECLARE v_recipient_id BIGINT UNSIGNED;  
    DECLARE v_status VARCHAR(10);  

    DECLARE EXIT HANDLER FOR SQLEXCEPTION  

    BEGIN  
        ROLLBACK;  
        RESIGNAL;  
    END;  

    START TRANSACTION;  

    SELECT  

        sender_id,  
        recipient_id,  
        status  

    INTO  

        v_sender_id,  
        v_recipient_id,  
        v_status  

    FROM friend_request  
    WHERE id = p_request_id  
    FOR UPDATE;  

    IF v_recipient_id <> p_user_id THEN  
        SIGNAL SQLSTATE '45000'  
        SET MESSAGE_TEXT = 'You cannot respond to this request';  
    END IF;  

    IF v_status <> 'pending' THEN  
        SIGNAL SQLSTATE '45000'  
        SET MESSAGE_TEXT = 'Friend request is no longer pending';  
    END IF;  

    IF p_response = 'accepted' THEN 

        INSERT INTO friends (  
            user_id_1,  
            user_id_2  
        )  
        VALUES (
        LEAST(v_sender_id, v_recipient_id),
        GREATEST(v_sender_id, v_recipient_id)
    );

    ELSEIF p_response <> 'declined' THEN  

        SIGNAL SQLSTATE '45000'  
        SET MESSAGE_TEXT = 'Invalid response';  

    END IF;  

    UPDATE friend_request  

    SET  
        status = p_response,  
        response_date = NOW()  
    WHERE id = p_request_id; 
  
    COMMIT;  
END //  

DELIMITER ; 

--8 check active discounts from highest to lowest on games
DELIMITER //

CREATE PROCEDURE GetBiggestDiscounts()
BEGIN

    SELECT
        game_id,
        title,
        original_price,
        discount_percentage,
        current_price,
        ROUND(original_price - current_price, 2) AS amount_saved

    FROM game_prices_view

    WHERE is_discounted = 1

    ORDER BY discount_percentage DESC;

END //

DELIMITER ;

--TRIGGERS

-- 1 prevent negative wallet balance on creation
DELIMITER //

CREATE TRIGGER check_wallet_balance_insert
BEFORE INSERT ON wallet
FOR EACH ROW
BEGIN

    IF NEW.balance < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Wallet balance cannot be negative';
    END IF;

END //

DELIMITER ;

--2 prevent negative wallet balance on updating
DELIMITER //

CREATE TRIGGER check_wallet_balance_update 
BEFORE UPDATE ON wallet 
FOR EACH ROW 
BEGIN 

    IF NEW.balance < 0 THEN 
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Wallet balance cannot be negative'; 
    END IF; 

END // 
DELIMITER ;

-- 3 check a user owns a game before starting session
DELIMITER //

CREATE TRIGGER check_game_ownership 

BEFORE INSERT ON session 
FOR EACH ROW 
BEGIN 

    IF NOT EXISTS ( 
        SELECT * 

        FROM library_game lg 
        JOIN library l ON lg.library_id = l.id 
        WHERE l.user_id = NEW.user_id 
        AND lg.game_id = NEW.game_id 

    ) THEN 

        SIGNAL SQLSTATE '45000' 

        SET MESSAGE_TEXT = 'User does not own this game'; 

    END IF; 

END // 
DELIMITER ;

-- 4 check a user owns a game before reviewing it 
DELIMITER //

CREATE TRIGGER check_review_ownership 
BEFORE INSERT ON reviews 
FOR EACH ROW 
BEGIN 

    IF NOT EXISTS ( 
        SELECT * 

        FROM library_game lg 
        JOIN library l ON lg.library_id = l.id 
        WHERE l.user_id = NEW.user_id 
        AND lg.game_id = NEW.game_id 

    ) THEN 

        SIGNAL SQLSTATE '45000' 

        SET MESSAGE_TEXT = 'You must own this game before reviewing it'; 

    END IF; 
END //

DELIMITER ;

-- 5 prevent user sending friend request to thenselves
DELIMITER //

CREATE TRIGGER trg_friend_request_no_self_insert
BEFORE INSERT ON friend_request
FOR EACH ROW
BEGIN
    IF NEW.sender_id = NEW.recipient_id THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Users cannot send friend requests to themselves';
    END IF;
END //

DELIMITER ;

-- 6 prevent user from commenting on their own review
    DELIMITER // 
 
CREATE TRIGGER prevent_own_review_comment 
BEFORE INSERT ON review_comment 
FOR EACH ROW 
BEGIN 
    IF EXISTS ( 
        SELECT 1 
        FROM reviews 
        WHERE id = NEW.review_id 
        AND user_id = NEW.user_id 
    ) THEN 
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'You cannot comment on your own review.'; 
    END IF; 
END // 
 
DELIMITER ; 

-- 7 prevent user from voting on their own review

DELIMITER // 
 
CREATE TRIGGER prevent_own_review_vote 
BEFORE INSERT ON review_vote 
FOR EACH ROW 
BEGIN 
    IF EXISTS ( 
        SELECT 1 
        FROM reviews 
        WHERE id = NEW.review_id 
        AND user_id = NEW.user_id 
    ) THEN 
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'You cannot vote on your own review.'; 
    END IF; 
END // 
 
DELIMITER ; 

-- 8 validate response date with request status
DELIMITER //

CREATE TRIGGER trg_friend_request_response_insert
BEFORE INSERT ON friend_request
FOR EACH ROW
BEGIN
    IF (NEW.status = 'pending' AND NEW.response_date IS NOT NULL)
    OR
    (NEW.status IN ('accepted', 'declined') AND NEW.response_date IS NULL) THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid friend request response date';
    END IF;
END //

DELIMITER ;

--VIEWS

--1 User profile information
CREATE VIEW user_profile_view AS 

SELECT 
    u.id, 
    u.username, 
    u.first_name, 
    u.last_name, 
    u.bio, 
    u.profile_image, 
    u.join_date, 
    w.balance, 
    w.currency, 

    (SELECT COUNT(*) 
     FROM library_game lg 
     JOIN library l ON lg.library_id = l.id 
     WHERE l.user_id = u.id) AS games_owned, 

    (SELECT COUNT(*) 
     FROM friends f 
     WHERE f.user_id_1 = u.id 
        OR f.user_id_2 = u.id) AS friends_count
	FROM users u 
	LEFT JOIN wallet w ON u.id = w.user_id; 

--2 User game library
CREATE VIEW user_library_view AS 

SELECT 
    l.user_id, 
    g.id AS game_id, 
    g.title, 
    g.header_image, 
    lg.purchase_date, 
    
    COALESCE( 
        SUM( 
            TIMESTAMPDIFF( 
                SECOND, 
                s.start_time, 
                COALESCE(s.end_time, NOW())) ) / 3600,0) AS total_hours, 

    MAX(s.start_time) AS last_played 
FROM library l 

JOIN library_game lg ON l.id = lg.library_id 
JOIN game g ON lg.game_id = g.id 

LEFT JOIN session s 
    ON s.user_id = l.user_id 
    AND s.game_id = g.id 

GROUP BY 
    l.user_id, 
    g.id, 
    g.title, 
    g.header_image, 
    lg.purchase_date; 

--3 User wishlist

CREATE VIEW user_wishlist_view AS

SELECT
    w.user_id,
    g.id AS game_id,
    g.title,
    g.description,

    gp.original_price,
    gp.discount_percentage,
    gp.current_price,

    g.header_image,
    wg.position,
    wg.date_added

FROM wishlist w

JOIN wishlist_game wg
    ON w.id = wg.wishlist_id

JOIN game g
    ON wg.game_id = g.id

JOIN game_prices_view gp
    ON g.id = gp.game_id;
--4 Game reviews
CREATE VIEW game_reviews_view AS 

SELECT 
    r.id AS review_id, 
    r.game_id, 
    g.title AS game_title, 
    r.user_id, 
    u.username, 
    r.recommended, 
    r.comment, 
    r.date_created
	FROM reviews r 

JOIN users u ON r.user_id = u.id 
JOIN game g ON r.game_id = g.id;

--5 Game ownership and playtime
CREATE VIEW game_ownership_view AS 

SELECT 
    g.id AS game_id, 
    g.title, 

    (SELECT COUNT(*) 
     FROM library_game lg 
     JOIN library l ON lg.library_id = l.id 
     WHERE lg.game_id = g.id) AS owners, 

    (SELECT COALESCE( 
        SUM( 
            TIMESTAMPDIFF( 
                SECOND, 
                s.start_time, 
                COALESCE(s.end_time, NOW()))) / 3600,0 ) 
     
    FROM session s 
    WHERE s.game_id = g.id) AS total_hours_played
	FROM game g;

--6 Game review statistics 
CREATE VIEW game_review_statistics_view AS 

SELECT 
    g.id AS game_id, 
    g.title, 

    (SELECT COUNT(*) 
     FROM reviews r 
     WHERE r.game_id = g.id) AS total_reviews, 

    (SELECT COALESCE( 
        AVG(r.recommended = 1) * 100, 0) 

    FROM reviews r 
    WHERE r.game_id = g.id) AS recommendation_percentage 

	FROM game g;

-- 7 recently played games
CREATE VIEW recently_played_games_view AS
SELECT
    s.user_id,
    s.game_id,
    g.title AS game_title,

    MAX(
        CASE
            WHEN s.end_time IS NULL THEN NOW()
            ELSE s.end_time
        END
    ) AS last_played,

    ROUND(
        SUM(
            TIMESTAMPDIFF(
                SECOND,
                s.start_time,
                COALESCE(s.end_time, NOW())
            )
        ) / 3600,
        2
    ) AS total_hours_played

FROM session s
JOIN game g ON s.game_id = g.id

GROUP BY
    s.user_id,
    s.game_id,
    g.title;

--8 game discounts
CREATE VIEW game_prices_view AS 
SELECT 
    g.id AS game_id, 
    g.title, 
    g.price AS original_price, 
 
    d.discount_percentage, 
 
    CASE 
        WHEN d.discount_percentage IS NOT NULL 
        THEN ROUND( 
            g.price * (1 - d.discount_percentage / 100), 
            2 
        ) 
        ELSE g.price 
    END AS current_price, 
 
    CASE 
        WHEN d.discount_percentage IS NOT NULL 
        THEN 1 
        ELSE 0 
    END AS is_discounted 
 
FROM game g 
 
LEFT JOIN ( 
    SELECT 
        game_id, 
        MAX(discount_percentage) AS discount_percentage 
    FROM game_discount 
    WHERE NOW() BETWEEN start_date AND end_date 
    GROUP BY game_id 
) d ON g.id = d.game_id; 

--INDEXES

--1 game_title 
CREATE INDEX game_title
ON game (title);

--2 User library and game ownership (for PurchaseGame)
CREATE INDEX library_game_library_game
ON library_game (library_id, game_id);

--reverse index (for game_ownership_view)
CREATE INDEX library_game_game_library
ON library_game (game_id, library_id);

--3 Wishlist (for wishlist game)
CREATE INDEX wishlist_game_wishlist_game
ON wishlist_game (wishlist_id, game_id);

--reverse index
CREATE INDEX wishlist_game_game_wishlist
ON wishlist_game (game_id, wishlist_id);

--4 Game sessions and playtime (for start and stop game)
CREATE INDEX session_user_game_end
ON session (user_id, game_id, end_time);

--reverse index
CREATE INDEX session_game_user
ON session (game_id, user_id);

--5 Reviews (for game_review_statistics_view)
CREATE INDEX reviews_game_date
ON reviews (game_id, date_created);

--reverse index (for friend functionality)
CREATE INDEX reviews_user_game
ON reviews (user_id, game_id);

--6 Friends (for when user_1 is first in query)
CREATE INDEX friends_user1_user2
ON friends (user_id_1, user_id_2);

--reverse index (for when user_2 is first in query)
CREATE INDEX friends_user2_user1
ON friends (user_id_2, user_id_1);

--7 Friend requests (for sending and accepting or denying requests)
CREATE INDEX friend_request_sender
ON friend_request (sender_id, recipient_id, status);

--reverse index (for pending/sent requests)
CREATE INDEX friend_request_recipient
ON friend_request (recipient_id, sender_id, status);

--8 Game tags (for game tag searches, filtering by tags)
CREATE INDEX user_game_tag_tag_game_user
ON user_game_tag (tag_id, game_id, user_id);

--9 Game discounts (for game_prices_view )
CREATE INDEX game_discount_game_dates
ON game_discount (game_id, start_date, end_date);

--10 Purchase history
INDEX library_game_purchase_date (library_id, purchase_date)

--11 Review Comment (for comments on review )
INDEX review_comment_review_created (review_id, created_at) --cant remove


 