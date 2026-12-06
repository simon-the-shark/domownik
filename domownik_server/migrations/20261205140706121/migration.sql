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
CREATE TABLE "category_ratio" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "category" text NOT NULL,
    "ratioA" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "expense_item" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "expenseId" uuid NOT NULL,
    "name" text NOT NULL,
    "amount" bigint NOT NULL,
    "discount" bigint NOT NULL,
    "split" text NOT NULL,
    "shareA" bigint NOT NULL,
    "shareB" bigint NOT NULL,
    "position" bigint NOT NULL
);

-- Indexes
CREATE INDEX "expense_item_expense_idx" ON "expense_item" USING btree ("expenseId");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "medicine" ADD COLUMN "stock" bigint;
ALTER TABLE "medicine" ADD COLUMN "wearDays" bigint;
ALTER TABLE "medicine" ADD COLUMN "inUseSince" timestamp without time zone;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "medicine_purchase" ADD COLUMN "units" bigint;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "medicine_usage" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "medicineId" uuid NOT NULL,
    "usedOn" timestamp without time zone NOT NULL,
    "usedBy" uuid
);

-- Indexes
CREATE INDEX "medicine_usage_medicine_idx" ON "medicine_usage" USING btree ("medicineId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "split_scheme" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "name" text NOT NULL,
    "store" text,
    "split" text NOT NULL,
    "customRatioA" bigint,
    "category" text,
    "itemRules" text,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "category_ratio"
    ADD CONSTRAINT "category_ratio_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "expense_item"
    ADD CONSTRAINT "expense_item_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "medicine_usage"
    ADD CONSTRAINT "medicine_usage_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "split_scheme"
    ADD CONSTRAINT "split_scheme_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR domownik
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('domownik', '20261205140706121', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261205140706121', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20260824182259319', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260824182259319', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261015164015382', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261015164015382', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_offline_sync
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_offline_sync', '20261029055509545', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261029055509545', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20260924105232991', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20260924105232991', "timestamp" = now();


COMMIT;
