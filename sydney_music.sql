--1. Artist: to store artists'information
CREATE TABLE Artist(
    artist_id SERIAL PRIMARY KEY, --increasing autometically, //can also use 
    --id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY
    login_name VARCHAR(168) NOT NULL UNIQUE, --artists' username 
    password VARCHAR(18) NOT NULL,
    full_name VARCHAR(168) NOT NULL, --necesssary
    email VARCHAR(168) NOT NULL UNIQUE, --maybe can not be unique
    phone VARCHAR(18) NOT NULL

);

--2. Customer: to store clients'information
CREATE TABLE Customer(
    customer_id SERIAL PRIMARY KEY, -- 
    login_name VARCHAR(168) NOT NULL UNIQUE, --
    password VARCHAR(18) NOT NULL, --
    full_name VARCHAR(168) NOT NULL, --necesssary
    email VARCHAR(168) NOT NULL UNIQUE, --
    phone VARCHAR(18) NOT NULL, --
    date_of_birth DATE NOT NULL, --DATE,INT,TEXT
    age INT NOT NULL -- calculated by trigger

);

--3. Staff:to store staffs'information
CREATE TABLE Staff(
    staff_id SERIAL PRIMARY KEY, -- 
    login_name VARCHAR(168) NOT NULL UNIQUE, --
    password VARCHAR(18) NOT NULL, --
    full_name VARCHAR(168) NOT NULL, --necesssary
    email VARCHAR(168) NOT NULL UNIQUE, --
    phone VARCHAR(18) NOT NULL, --
    address TEXT NOT NULL, --
    compensation NUMERIC(10,2) NOT NULL CHECK (compensation >= 0) --making sure salary is positive or zero

);

----4. Genre:to store musics'genre
CREATE TABLE Genre(
    genre_id SERIAL PRIMARY KEY, -- 
    genre_name VARCHAR(168) NOT NULL UNIQUE --

);

--5. Album: to store albums'information
    CREATE TABLE Album(
    album_id SERIAL PRIMARY KEY, --increasing autometically, //can also use 
    album_title VARCHAR(168) NOT NULL, --
    most_popular_track_id INT, --empty temporary
    release_date DATE NOT NULL

);

--6. Track: to store music'core information
CREATE TABLE Track(
    track_id SERIAL PRIMARY KEY, --
    track_title VARCHAR(168) NOT NULL, --
    duration INT NOT NULL CHECK (duration > 0), --
    genre_id INT NOT NULL REFERENCES Genre(genre_id) ON DELETE RESTRICT -- connect with Genre table
-- fid INT NOT NULL REFERENCES table(fid) ON DELETE RESTRICT|CASCADE//constrict or cascading delete
);

--7. Track_Album: to store connection between track and album table
CREATE TABLE Track_Album(
    track_id INT REFERENCES Track(track_id) ON DELETE CASCADE, --
    album_id INT REFERENCES Album(album_id) ON DELETE CASCADE, --
    PRIMARY KEY (track_id,album_id) -- both are primary key

);

--8. Track_Artist: to store connection between track and album artist
CREATE TABLE Track_Artist(
    track_id INT REFERENCES Track(track_id) ON DELETE CASCADE, --
    artist_id INT REFERENCES Artist(artist_id) ON DELETE CASCADE, --
    role VARCHAR(68) NOT NULL, --
    PRIMARY KEY (track_id,artist_id) -- both are primary key

);

--9. Listen_Record: to store connection between track and album artist
CREATE TABLE Listen_Record(
    customer_id INT REFERENCES Customer(customer_id) ON DELETE CASCADE, --
    track_id INT REFERENCES Track(track_id) ON DELETE CASCADE, --
    listen_count INT NULL DEFAULT 0 CHECK (listen_count >= 0), --
    PRIMARY KEY (customer_id,track_id) -- both are primary key

);

--10. Review: 
CREATE TABLE Review(
    review_id SERIAL PRIMARY KEY, --
    customer_id INT NOT NULL REFERENCES Customer(customer_id) ON DELETE CASCADE, --
    track_id INT NOT NULL REFERENCES Track(track_id) ON DELETE CASCADE, --
    rating INT NOT NULL CHECK(rating BETWEEN 1 AND 5), --
    comment_text TEXT, --
    create_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, --
    is_deleted BOOLEAN NOT NULL DEFAULT FALSE, --
    delete_time TIMESTAMP, --
    delete_reason TEXT, --
    staff_id INT REFERENCES Staff(staff_id) ON DELETE SET NULL, --
    CONSTRAINT delete_consistency CHECK(
        (is_deleted = TRUE AND delete_time IS NOT NULL AND delete_reason IS NOT NULL AND staff_id IS NOT NULL) OR
        (is_deleted = FALSE AND delete_time IS NULL AND delete_reason IS NULL AND staff_id IS NULL)
    ) --

);

--11. Playlist
CREATE TABLE Playlist(
    playlist_id SERIAL PRIMARY KEY,
    customer_id INT NOT NULL REFERENCES Customer(customer_id) ON DELETE CASCADE, --
    playlist_name VARCHAR(168) NOT NULL, --
    create_time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP, --
    UNIQUE (customer_id, playlist_name) --

);

--12. Playlist_Track
CREATE TABLE Playlist_Track(
    playlist_id INT REFERENCES Playlist(playlist_id) ON DELETE CASCADE, --
    track_id INT REFERENCES Track(track_id) ON DELETE CASCADE, --
    track_order INT NOT NULL CHECK (track_order >= 1), -- 
    PRIMARY KEY (playlist_id, track_id), --
    UNIQUE (playlist_id, track_order) --

);

--SUPPLEMENT
ALTER TABLE Album 
ADD CONSTRAINT fk_popular_track 
FOREIGN KEY (most_popular_track_id) 
REFERENCES Track(track_id) 
ON DELETE SET NULL;  -- NULL when favourate music is cancled

--TRIGGER
--1. calculate age
CREATE OR REPLACE FUNCTION calculate_customer_age() --
RETURNS TRIGGER AS $$
BEGIN
NEW.age = EXTRACT(YEAR FROM CURRENT_DATE) --
- EXTRACT(YEAR FROM NEW.date_of_birth)
-CASE
WHEN (EXTRACT(MONTH FROM CURRENT_DATE) < EXTRACT(MONTH FROM NEW.date_of_birth)) --
OR (EXTRACT(MONTH FROM CURRENT_DATE) = EXTRACT(MONTH FROM NEW.date_of_birth))
AND EXTRACT(DAY FROM CURRENT_DATE) < EXTRACT(DAY FROM NEW.date_of_birth)
THEN 1
ELSE 0
END;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;
 
-- 2. attach trigger
CREATE TRIGGER trigger_calc_age_before_insert
BEFORE INSERT ON Customer
FOR EACH ROW EXECUTE FUNCTION calculate_customer_age();


--insert data
-- 1. insert genre
INSERT INTO Genre (genre_name) VALUES 
('Yodel'), ('Bel canto'), ('ancient style');

-- 2. insert artist
INSERT INTO Artist (full_name, email, login_name, password, phone)
VALUES ('shaungsheng', 'shuangsheng@example.com', 'shuang_sheng', 'ex_pwd_1', '123-456-7890');

-- 3. insert customer
INSERT INTO Customer (full_name, email, login_name, password, phone, date_of_birth)
VALUES ('John Doe', 'john@example.com', 'john_doe', 'ex_pwd_2', '123-123-4124', '1900-01-15');

-- 4. insert staff
INSERT INTO Staff (full_name, email, login_name, password, phone, address, compensation)
VALUES ('PP', 'PP@example.com', 'P_P', 'ex_pwd_3', '345-124-0123', 'REFERN 12', 80000.00);

-- 5. insert album
INSERT INTO Album (album_title, release_date)
VALUES ('AIR', '2012-10-21');

-- 6. insert song
INSERT INTO Track (track_title, duration, genre_id)
VALUES ('SUN', 201, 1);

-- 7. insert connection between song and album
INSERT INTO Track_Album (track_id, album_id)
VALUES (1, 1);

-- 8. insert connection between song and artist
INSERT INTO Track_Artist (track_id, artist_id, role)
VALUES (1, 1, 'Vocals');

-- 9. insert most popular song in the album
UPDATE Album SET most_popular_track_id = 1 WHERE album_id = 1;

-- 10. insert record
INSERT INTO Listen_Record (customer_id, track_id, listen_count)
VALUES (1, 1, 15);

-- 11. insert somment
INSERT INTO Review (customer_id, track_id, rating, comment_text)
VALUES (1, 1, 5, 'NICE！');

-- 12. insert favourate song
INSERT INTO Playlist (customer_id, playlist_name)
VALUES (1, 'FAVOURATE OF MINE ');

-- 13. insert connection between playlist and track
INSERT INTO Playlist_Track (playlist_id, track_id, track_order)
VALUES (1, 1, 1);


	
	

	
	

