-- Add your database schema definitions (CREATE TABLE statements) here

-- Tables already from steam (category, company,game_company game, game_category, game_genre, game_language, game_tag, genre, language, tag)

-- USERS - store account and profile information
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    `password` VARCHAR(255) NOT NULL,
    date_of_birth DATE NULL,
    join_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    bio TEXT NULL,
    profile_image VARCHAR(500) NULL,
    username VARCHAR(50) NOT NULL,

    CONSTRAINT pk_users PRIMARY KEY (id),
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT uq_users_username UNIQUE (username)
);


-- WALLET - store users balance and currency
CREATE TABLE wallet (
    user_id BIGINT UNSIGNED NOT NULL,
    balance DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    currency CHAR(3) NOT NULL DEFAULT 'USD',

    CONSTRAINT pk_wallet PRIMARY KEY (user_id),
    CONSTRAINT fk_wallet_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_wallet_balance CHECK (balance >= 0)
);

-- LIBRARY - a users personal game library
CREATE TABLE library (
    id BIGINT UNSIGNED AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_library PRIMARY KEY (id),
    CONSTRAINT uq_library_user UNIQUE (user_id),
    CONSTRAINT fk_library_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
);



-- LIBARY GAME - connects games to library and purcahse
CREATE TABLE library_game (
    library_id BIGINT UNSIGNED NOT NULL,
    game_id BIGINT UNSIGNED NOT NULL,
    purchase_price DECIMAL(10,2) NOT NULL,
    purchase_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_library_game PRIMARY KEY (library_id, game_id),
    CONSTRAINT fk_library_game_library FOREIGN KEY (library_id)
        REFERENCES library(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_library_game_game FOREIGN KEY (game_id)
        REFERENCES game(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_library_game_purchase_price CHECK (purchase_price >= 0),

    INDEX idx_library_game_purchase_date (library_id, purchase_date)
);


-- WISHLIST - users wishlist
CREATE TABLE wishlist (
    id BIGINT UNSIGNED AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_wishlist PRIMARY KEY (id),
    CONSTRAINT uq_wishlist_user UNIQUE (user_id),
    CONSTRAINT fk_wishlist_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
);


-- WISHLIST_GAME - connects games to wishlist and date added
CREATE TABLE wishlist_game (
    wishlist_id BIGINT UNSIGNED NOT NULL,
    game_id BIGINT UNSIGNED NOT NULL,
    position INT UNSIGNED NOT NULL,
    date_added DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_wishlist_game PRIMARY KEY (wishlist_id, game_id),
    CONSTRAINT uq_wishlist_game_user_position UNIQUE (wishlist_id, position),
    CONSTRAINT fk_wishlist_game_wishlist FOREIGN KEY (wishlist_id)
        REFERENCES wishlist(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_wishlist_game_game FOREIGN KEY (game_id)
        REFERENCES game(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT chk_wishlist_game_position CHECK (position > 0)
);

-- SESSION - records when users play a game
CREATE TABLE `session` (
    id BIGINT UNSIGNED AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    game_id BIGINT UNSIGNED NOT NULL,
    start_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    end_time DATETIME NULL,

    CONSTRAINT pk_session PRIMARY KEY (id),
    CONSTRAINT fk_session_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_session_game FOREIGN KEY (game_id)
        REFERENCES game(id) ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT chk_session_times CHECK (
        end_time IS NULL OR end_time >= start_time
    ),

    INDEX idx_session_user_game (user_id, game_id),
    INDEX idx_session_user_start (user_id, start_time)
);



-- REVIEWS - game reviews
CREATE TABLE reviews (
    id BIGINT UNSIGNED AUTO_INCREMENT,
    user_id BIGINT UNSIGNED NOT NULL,
    game_id BIGINT UNSIGNED NOT NULL,
    recommended BOOLEAN NOT NULL,
    comment TEXT NULL,
    date_created DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_reviews PRIMARY KEY (id),
    CONSTRAINT uq_reviews_user_game UNIQUE (user_id, game_id),
    CONSTRAINT fk_reviews_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_reviews_game FOREIGN KEY (game_id)
        REFERENCES game(id) ON DELETE CASCADE ON UPDATE CASCADE,

    INDEX idx_reviews_game_date (game_id, date_created)
);

-- REVIEW VOTE - records helpful or unhelpful votes on a review
CREATE TABLE review_vote (
    review_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    vote ENUM('helpful', 'unhelpful') NOT NULL,

    CONSTRAINT pk_review_vote PRIMARY KEY (review_id, user_id),
    CONSTRAINT fk_review_vote_review FOREIGN KEY (review_id)
        REFERENCES reviews(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_review_vote_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- REVIEW COMMENT - stores comments on a review
CREATE TABLE review_comment (
    id BIGINT UNSIGNED AUTO_INCREMENT,
    review_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    comment_text TEXT NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_review_comment PRIMARY KEY (id),
    CONSTRAINT fk_review_comment_review FOREIGN KEY (review_id)
        REFERENCES reviews(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_review_comment_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,

    INDEX idx_review_comment_review_created (review_id, created_at)
);

-- FRIEND_REQUEST - stores sent and recieved friend requests
CREATE TABLE friend_request (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    sender_id BIGINT UNSIGNED NOT NULL,
    recipient_id BIGINT UNSIGNED NOT NULL,
    `status` ENUM('pending', 'accepted', 'declined') NOT NULL DEFAULT 'pending',
    sent_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    response_date DATETIME NULL,

    CONSTRAINT fk_friend_request_sender FOREIGN KEY (sender_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_friend_request_recipient FOREIGN KEY (recipient_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT uq_friend_request_pair UNIQUE (sender_id, recipient_id),

    INDEX idx_friend_request_receiver_status (recipient_id, `status`)
);


-- FRIENDS - stores accepted friendships (smaller user id appears first)
CREATE TABLE friends (
    id BIGINT UNSIGNED AUTO_INCREMENT,
    user_id_1 BIGINT UNSIGNED NOT NULL,
    user_id_2 BIGINT UNSIGNED NOT NULL,
    friends_since DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_friends PRIMARY KEY (id),
    CONSTRAINT uq_friends_pair UNIQUE (user_id_1, user_id_2),

    CONSTRAINT fk_friends_users_1 FOREIGN KEY (user_id_1)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,

    CONSTRAINT fk_friends_users_2 FOREIGN KEY (user_id_2)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
);

-- USER GAME TAG - records user selected tags for games
CREATE TABLE user_game_tag (
    user_id BIGINT UNSIGNED NOT NULL,
    game_id BIGINT UNSIGNED NOT NULL,
    tag_id BIGINT UNSIGNED NOT NULL,

    CONSTRAINT pk_user_game_tag PRIMARY KEY (user_id, game_id, tag_id),
    CONSTRAINT fk_user_game_tag_user FOREIGN KEY (user_id)
        REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_user_game_tag_game FOREIGN KEY (game_id)
        REFERENCES game(id) ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_user_game_tag_tag FOREIGN KEY (tag_id)
        REFERENCES tag(id) ON DELETE CASCADE ON UPDATE CASCADE
);

--extra: GAME_DISCOUNT - stores discount info for games 
CREATE TABLE game_discount (
    discount_id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    game_id BIGINT UNSIGNED NOT NULL,
    discount_percentage DECIMAL(5,2) NOT NULL,
    start_date DATETIME NOT NULL,
    end_date DATETIME NOT NULL,

    CONSTRAINT fk_discount_game
        FOREIGN KEY (game_id)
        REFERENCES game(id)
        ON DELETE CASCADE,

    CONSTRAINT chk_discount_percentage
        CHECK (discount_percentage > 0 AND discount_percentage <= 100),

    CONSTRAINT chk_discount_dates
        CHECK (end_date > start_date)
);
    
-- Add any necessary indexes, constraints, or relationships between tables



-- Add your roles, an example user for each role, and their permissions

CREATE ROLE
    'user_role',
    'store_editor_role',
    'customer_support_role',
    'database_admin_role';

-- Steam_app permissions
GRANT SELECT ON Steam.category TO 'user_role';
GRANT SELECT ON Steam.company TO 'user_role';
GRANT SELECT ON Steam.game TO 'user_role';
GRANT SELECT ON Steam.game_category TO 'user_role';
GRANT SELECT ON Steam.game_company TO 'user_role';
GRANT SELECT ON Steam.game_genre TO 'user_role';
GRANT SELECT ON Steam.game_language TO 'user_role';
GRANT SELECT ON Steam.game_tag TO 'user_role';
GRANT SELECT ON Steam.genre TO 'user_role';
GRANT SELECT ON Steam.language TO 'user_role';
GRANT SELECT ON Steam.tag TO 'user_role';
GRANT SELECT ON Steam.friend_request TO 'user_role';
GRANT SELECT ON Steam.friends TO 'user_role';
GRANT SELECT ON Steam.library TO 'user_role';
GRANT SELECT ON Steam.library_game TO 'user_role';
GRANT SELECT ON Steam.review_comment TO 'user_role';
GRANT SELECT ON Steam.review_vote TO 'user_role';
GRANT SELECT ON Steam.reviews TO 'user_role';
GRANT SELECT ON Steam.session TO 'user_role';
GRANT SELECT ON Steam.user_game_tag TO 'user_role';
GRANT SELECT ON Steam.users TO 'user_role';
GRANT SELECT ON Steam.wallet TO 'user_role';
GRANT SELECT ON Steam.wishlist TO 'user_role';
GRANT SELECT ON Steam.wishlist_game TO 'user_role';

-- Store_editiors permissions
GRANT SELECT, INSERT, UPDATE
ON Steam.category TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.company TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.game TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.game_category TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.game_company TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.game_genre TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.game_language TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.game_tag TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.genre TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.language TO 'store_editor_role';

GRANT SELECT, INSERT, UPDATE
ON Steam.tag TO 'store_editor_role';

-- customer_support permissions

GRANT SELECT (
    id,
    first_name,
    last_name,
    email,
    date_of_birth,
    join_date,
    bio,
    profile_image,
    username
)
ON Steam.users TO 'customer_support_role';

GRANT SELECT ON Steam.library TO 'customer_support_role';

GRANT SELECT ON Steam.library_game TO 'customer_support_role';

GRANT SELECT ON Steam.game TO 'customer_support_role';

GRANT SELECT ON Steam.wallet TO 'customer_support_role';

-- admin permissions
GRANT ALL PRIVILEGES
ON Steam.*
TO 'database_admin_role'
WITH GRANT OPTION;

-- You are NOT required to add the schema for the tables provided to you in the
-- starting database.
