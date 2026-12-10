BEGIN;

--
-- Function: gen_random_uuid_v7()
-- Source: https://gist.github.com/kjmph/5bd772b2c2df145aa645b837da7eca74
-- License: MIT (copyright notice included on the generator source code).
--
create or replace function gen_random_uuid_v7()
returns uuid
as $$
begin
  -- use random v4 uuid as starting point (which has the same variant we need)
  -- then overlay timestamp
  -- then set version 7 by flipping the 2 and 1 bit in the version 4 string
  return encode(
    set_bit(
      set_bit(
        overlay(uuid_send(gen_random_uuid())
                placing substring(int8send(floor(extract(epoch from clock_timestamp()) * 1000)::bigint) from 3)
                from 1 for 6
        ),
        52, 1
      ),
      53, 1
    ),
    'hex')::uuid;
end
$$
language plpgsql
volatile;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "packing_rule" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "builtInKey" text,
    "name" text NOT NULL,
    "category" text NOT NULL,
    "amount" bigint NOT NULL,
    "everyDays" bigint,
    "extra" bigint NOT NULL DEFAULT 0,
    "coldBelow" bigint,
    "hotFrom" bigint,
    "rain" boolean NOT NULL DEFAULT false,
    "snow" boolean NOT NULL DEFAULT false,
    "tag" text,
    "minNights" bigint,
    "memberId" uuid,
    "enabled" boolean NOT NULL DEFAULT true,
    "updatedAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "trip" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "title" text NOT NULL,
    "startsOn" timestamp without time zone NOT NULL,
    "endsOn" timestamp without time zone NOT NULL,
    "destination" text,
    "eventId" uuid,
    "tags" text,
    "laundry" boolean NOT NULL DEFAULT false,
    "weatherSource" text,
    "minTemp" double precision,
    "maxTemp" double precision,
    "rainDays" bigint,
    "snowDays" bigint,
    "weatherDays" bigint,
    "weatherPlace" text,
    "weatherUpdatedAt" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "trip_event_idx" ON "trip" USING btree ("eventId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "trip_item" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "tripId" uuid NOT NULL,
    "memberId" uuid NOT NULL,
    "lineKey" text,
    "name" text,
    "category" text,
    "quantity" bigint,
    "packed" boolean NOT NULL DEFAULT false,
    "skipped" boolean NOT NULL DEFAULT false,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "trip_item_trip_idx" ON "trip_item" USING btree ("tripId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "trip_list" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "tripId" uuid NOT NULL,
    "memberId" uuid NOT NULL,
    "supplyReserve" double precision NOT NULL DEFAULT 2.0,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "trip_list_trip_idx" ON "trip_list" USING btree ("tripId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "packing_rule"
    ADD CONSTRAINT "packing_rule_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "trip"
    ADD CONSTRAINT "trip_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "trip_item"
    ADD CONSTRAINT "trip_item_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "trip_list"
    ADD CONSTRAINT "trip_list_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR domownik
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('domownik', '20261210205014415-trips', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261210205014415-trips', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_offline_sync
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_offline_sync', '20261205012547539', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261205012547539', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
