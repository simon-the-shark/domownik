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
CREATE TABLE "apartment_balance" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "accountKey" text NOT NULL,
    "community" text NOT NULL,
    "bankAccount" text,
    "titles" text,
    "balance" bigint NOT NULL,
    "upcoming" bigint NOT NULL,
    "lastPaymentOn" timestamp without time zone,
    "lastStatementOn" timestamp without time zone,
    "syncedAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "apartment_entry" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "kind" text NOT NULL,
    "month" timestamp without time zone NOT NULL,
    "title" text NOT NULL,
    "amount" bigint NOT NULL,
    "entryOn" timestamp without time zone,
    "note" text,
    "key" text NOT NULL
);

-- Indexes
CREATE INDEX "apartment_entry_month_idx" ON "apartment_entry" USING btree ("month");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "apartment_notice" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "kind" text NOT NULL,
    "title" text NOT NULL,
    "body" text,
    "at" timestamp without time zone,
    "link" text,
    "key" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "apartment_notice_created_idx" ON "apartment_notice" USING btree ("createdAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "tomojdom_account" (
    "id" bigserial PRIMARY KEY,
    "spaceUuid" uuid NOT NULL,
    "userNumber" bigint NOT NULL,
    "token" text NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "communityId" bigint NOT NULL,
    "communityName" text NOT NULL,
    "ownerUserId" uuid NOT NULL,
    "lastError" text,
    "lastSyncedAt" timestamp without time zone,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "tomojdom_account_space_idx" ON "tomojdom_account" USING btree ("spaceUuid");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "tomojdom_link" (
    "id" bigserial PRIMARY KEY,
    "spaceUuid" uuid NOT NULL,
    "key" text NOT NULL,
    "rowId" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "tomojdom_link_key_idx" ON "tomojdom_link" USING btree ("spaceUuid", "key");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "apartment_balance"
    ADD CONSTRAINT "apartment_balance_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "apartment_entry"
    ADD CONSTRAINT "apartment_entry_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "apartment_notice"
    ADD CONSTRAINT "apartment_notice_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR domownik
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('domownik', '20261211004235529', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261211004235529', "timestamp" = now();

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
