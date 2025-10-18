-- USERS: basic user info
DROP TABLE IF EXISTS comments, likes, follows, posts, users CASCADE;

CREATE TABLE users (
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password TEXT NOT NULL,
    bio TEXT,
    created_at TIMESTAMP DEFAULT NOW()
);

-- POSTS: users’ messages ("chirps")
CREATE TABLE posts (
    post_id SERIAL PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);

-- FOLLOWS: users following other users
CREATE TABLE follows (
    follower_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    followed_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    followed_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (follower_id, followed_id)
);

-- LIKES: users liking posts
CREATE TABLE likes (
    user_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    post_id INT NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    liked_at TIMESTAMP DEFAULT NOW(),
    PRIMARY KEY (user_id, post_id)
);

-- COMMENTS: users commenting on posts
CREATE TABLE comments (
    comment_id SERIAL PRIMARY KEY,
    post_id INT NOT NULL REFERENCES posts(post_id) ON DELETE CASCADE,
    user_id INT NOT NULL REFERENCES users(user_id) ON DELETE CASCADE,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT NOW()
);


-- PROCEDURES & FUNCTIONS


-- CREATE USER
CREATE OR REPLACE PROCEDURE create_user(
    _username VARCHAR(50),
    _name VARCHAR(100),
    _email VARCHAR(255),
    _password TEXT,
    _bio TEXT DEFAULT NULL
)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO users (username, name, email, password, bio)
    VALUES (_username, _name, _email, _password, _bio);
END;
$$;

-- READ USER (returns table)
CREATE OR REPLACE FUNCTION get_user(_user_id INT)
RETURNS TABLE (
    user_id INT,
    username VARCHAR,
    name VARCHAR,
    email VARCHAR,
    bio TEXT,
    created_at TIMESTAMP
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT u.user_id, u.username, u.name, u.email, u.bio, u.created_at
    FROM users u
    WHERE u.user_id = _user_id;
END;
$$;

-- UPDATE USER BIO
CREATE OR REPLACE PROCEDURE update_user_bio(_user_id INT, _bio TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE users
    SET bio = _bio
    WHERE user_id = _user_id;
END;
$$;

-- DELETE USER
CREATE OR REPLACE PROCEDURE delete_user(_user_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM users WHERE user_id = _user_id;
END;
$$;

-- CREATE POST
CREATE OR REPLACE PROCEDURE create_post(_user_id INT, _content TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO posts (user_id, content) VALUES (_user_id, _content);
END;
$$;

-- READ POSTS BY USER
CREATE OR REPLACE FUNCTION get_user_posts(_user_id INT)
RETURNS TABLE (
    post_id INT,
    content TEXT,
    created_at TIMESTAMP
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT p.post_id, p.content, p.created_at
    FROM posts p
    WHERE p.user_id = _user_id
    ORDER BY p.created_at DESC;
END;
$$;

-- DELETE POST
CREATE OR REPLACE PROCEDURE delete_post(_post_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM posts WHERE post_id = _post_id;
END;
$$;

-- ADD COMMENT
CREATE OR REPLACE PROCEDURE add_comment(_post_id INT, _user_id INT, _content TEXT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO comments (post_id, user_id, content)
    VALUES (_post_id, _user_id, _content);
END;
$$;

-- LIKE A POST
CREATE OR REPLACE PROCEDURE like_post(_user_id INT, _post_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO likes (user_id, post_id)
    VALUES (_user_id, _post_id)
    ON CONFLICT DO NOTHING;
END;
$$;

-- UNLIKE A POST
CREATE OR REPLACE PROCEDURE unlike_post(_user_id INT, _post_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM likes
    WHERE user_id = _user_id AND post_id = _post_id;
END;
$$;

-- FOLLOW USER
CREATE OR REPLACE PROCEDURE follow_user(_follower_id INT, _followed_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    IF _follower_id = _followed_id THEN
        RAISE EXCEPTION 'User cannot follow themselves';
    END IF;

    INSERT INTO follows (follower_id, followed_id)
    VALUES (_follower_id, _followed_id)
    ON CONFLICT DO NOTHING;
END;
$$;

-- UNFOLLOW USER
CREATE OR REPLACE PROCEDURE unfollow_user(_follower_id INT, _followed_id INT)
LANGUAGE plpgsql
AS $$
BEGIN
    DELETE FROM follows
    WHERE follower_id = _follower_id AND followed_id = _followed_id;
END;
$$;


-- DEMO DATA


-- Create users
CALL create_user('chirpking', 'Chirp King', 'king@chirp.io', 'supersecret', 'Building the future of chirps');
CALL create_user('birdqueen', 'Bird Queen', 'queen@chirp.io', 'verysecret', 'Ruling the skies!');

-- Make a post
CALL create_post(1, 'First chirp! Hello world!');

-- Like a post
CALL like_post(1, 1);

-- Follow another user
CALL follow_user(1, 2);


-- DEMO OUTPUT


-- Show all users
SELECT * FROM users;

-- Show posts by Chirp King
SELECT * FROM get_user_posts(1);

-- Show follow relationships
SELECT * FROM follows;