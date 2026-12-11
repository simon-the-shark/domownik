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
CREATE TABLE "bank_account" (
    "id" bigserial PRIMARY KEY,
    "connectionId" bigint NOT NULL,
    "accountUid" text NOT NULL,
    "ibanHash" text,
    "maskedNumber" text NOT NULL,
    "name" text,
    "currency" text,
    "payerId" uuid,
    "enabled" boolean NOT NULL,
    "syncedFrom" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "bank_account_connection_idx" ON "bank_account" USING btree ("connectionId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "bank_auth_state" (
    "id" bigserial PRIMARY KEY,
    "state" text NOT NULL,
    "spaceUuid" uuid NOT NULL,
    "userId" uuid NOT NULL,
    "aspspName" text NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "bank_auth_state_idx" ON "bank_auth_state" USING btree ("state");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "bank_connection" (
    "id" bigserial PRIMARY KEY,
    "spaceUuid" uuid NOT NULL,
    "aspspName" text NOT NULL,
    "sessionId" text NOT NULL,
    "validUntil" timestamp without time zone NOT NULL,
    "ownerUserId" uuid NOT NULL,
    "lastSyncedAt" timestamp without time zone,
    "lastError" text,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "bank_connection_space_idx" ON "bank_connection" USING btree ("spaceUuid");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "bank_transaction" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "status" text NOT NULL,
    "externalKey" text NOT NULL,
    "accountLabel" text NOT NULL,
    "payerId" uuid,
    "amount" bigint NOT NULL,
    "currency" text NOT NULL,
    "bookedOn" timestamp without time zone NOT NULL,
    "counterparty" text,
    "description" text,
    "category" text,
    "savedId" uuid,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "bank_transaction_key_idx" ON "bank_transaction" USING btree ("spaceId", "externalKey");
CREATE INDEX "bank_transaction_booked_idx" ON "bank_transaction" USING btree ("bookedOn");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "bank_account"
    ADD CONSTRAINT "bank_account_fk_0"
    FOREIGN KEY("connectionId")
    REFERENCES "bank_connection"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "bank_transaction"
    ADD CONSTRAINT "bank_transaction_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR domownik
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('domownik', '20261211164222615-bank-sync', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261211164222615-bank-sync', "timestamp" = now();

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
