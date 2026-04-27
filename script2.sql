DROP TABLE IF EXISTS visits CASCADE;
DROP TABLE IF EXISTS points_of_interest CASCADE;
DROP TABLE IF EXISTS locations CASCADE;
DROP TABLE IF EXISTS creatures CASCADE;
DROP TABLE IF EXISTS groups CASCADE;

CREATE TABLE groups (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL
);

CREATE TABLE creatures (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    type TEXT NOT NULL,
    group_id INTEGER REFERENCES groups(id) ON DELETE SET NULL
);

CREATE TABLE locations (
    id SERIAL PRIMARY KEY,
    type TEXT NOT NULL
);

CREATE TABLE points_of_interest (
    id SERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    type TEXT NOT NULL,
    location_id INTEGER NOT NULL REFERENCES locations(id) ON DELETE CASCADE
);

CREATE TABLE visits (
    id SERIAL PRIMARY KEY,
    creature_id INTEGER NOT NULL REFERENCES creatures(id) ON DELETE CASCADE,
    location_id INTEGER NOT NULL REFERENCES locations(id) ON DELETE CASCADE,
    poi_id INTEGER REFERENCES points_of_interest(id) ON DELETE SET NULL,
    time_enter TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    time_exit TIMESTAMP CHECK (time_exit IS NULL OR time_exit > time_enter)
);

CREATE OR REPLACE FUNCTION force_proper_location_id()
RETURNS TRIGGER AS $$
DECLARE
    poi_to_insert INTEGER;
    location_to_insert INTEGER;
    proper_location INTEGER;
BEGIN
    poi_to_insert := NEW.poi_id;
    location_to_insert := NEW.location_id;

    IF poi_to_insert IS NULL THEN
        RETURN NEW;
    END IF;

    SELECT location_id INTO proper_location FROM points_of_interest
    WHERE points_of_interest.id = poi_to_insert;

    IF location_to_insert IS DISTINCT FROM proper_location THEN
        NEW.location_id := proper_location;
        RAISE NOTICE 'Ваша локация была неверна и была заменена на %', proper_location;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER force_proper_location_id
BEFORE INSERT OR UPDATE ON visits
FOR EACH ROW
EXECUTE FUNCTION force_proper_location_id();

-- И в самом деле, нигде не было заметно ни малейших следов пребывания человека
-- ни расчищенных пространств, ни приведенных в порядок, обузданных рек.
-- Лишь в одном месте кое-что говорило о том, что когда-то здесь жили люди:
-- за много миль от молодых людей над зеленым покровом леса, как сломанный
-- клык, высились белые руины какого-то здания. На всем же остальном пространстве
-- джунгли взяли свое.

INSERT INTO groups (name) VALUES
('Молодые люди');

INSERT INTO creatures (name, type, group_id) VALUES
('Вуди', 'Человек', 1),
('Люси', 'Человек', 1),
('Джэк', 'Человек', 1),
('Джек', 'Человек', 1);

INSERT INTO locations (type) VALUES
('Джунгли'),
('Расчищенные пространство'),
('Необузданная река');

INSERT INTO points_of_interest (name, type, location_id) VALUES
('Белые руины', 'Здание', 1),
('Чёрные руины', 'Здание', 2);

INSERT INTO visits (creature_id, location_id, poi_id, time_enter) VALUES
(1, 1, 1, '2023-10-27 10:00:00'),
(2, 1, 1, '2023-10-27 10:01:00'),
(3, 1, 1, '2023-10-27 10:01:17'),
(4, 1, 1, '2023-10-27 10:02:08');

INSERT INTO visits (creature_id, location_id, poi_id, time_enter, time_exit) VALUES
(1, 2, 2, '2023-9-26 9:00:00', '2023-10-26 10:00:00'),
(2, 2, 2, '2023-9-26 9:01:00', '2023-10-26 10:00:01');

CREATE OR REPLACE FUNCTION find_creature_location(search_id integer) RETURNS integer AS $$
    SELECT location_id FROM visits AS result
    WHERE time_exit IS NULL AND creature_id = search_id
    ORDER BY id DESC
    LIMIT 1;
$$ LANGUAGE SQL;


CREATE OR REPLACE FUNCTION find_location_creatures(search_id integer) RETURNS SETOF integer AS $$
    SELECT creature_id FROM visits AS result
    WHERE time_exit IS NULL AND location_id = search_id;
$$ LANGUAGE SQL;

INSERT INTO visits (creature_id, location_id, poi_id, time_enter) VALUES
(1, 1, 2, '2024-10-27 10:00:00');
