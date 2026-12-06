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
-- ACTION ALTER TABLE
--
ALTER TABLE "calendar_event" ADD COLUMN "googleCalendarId" text;
ALTER TABLE "calendar_event" ADD COLUMN "recurrence" text;
ALTER TABLE "calendar_event" ADD COLUMN "recurringEventId" text;
ALTER TABLE "calendar_event" ADD COLUMN "originalStartsAt" timestamp without time zone;
ALTER TABLE "calendar_event" ADD COLUMN "cancelled" boolean NOT NULL DEFAULT false;
ALTER TABLE "calendar_event" ADD COLUMN "busyOnly" boolean NOT NULL DEFAULT false;
ALTER TABLE "calendar_event" ADD COLUMN "updatedAt" timestamp without time zone;
ALTER TABLE "calendar_event" ADD COLUMN "googleSyncedAt" timestamp without time zone;
ALTER TABLE "calendar_event" ADD COLUMN "deletedAt" timestamp without time zone;
ALTER TABLE "calendar_event" ADD COLUMN "conflictNote" text;
CREATE INDEX "calendar_event_google_idx" ON "calendar_event" USING btree ("googleEventId");
--
-- ACTION CREATE TABLE
--
CREATE TABLE "cookidoo_account" (
    "id" bigserial PRIMARY KEY,
    "spaceUuid" uuid NOT NULL,
    "email" text NOT NULL,
    "locale" text NOT NULL,
    "accessToken" text NOT NULL,
    "refreshToken" text NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "pushAdditional" boolean NOT NULL DEFAULT false,
    "lastError" text,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "cookidoo_account_space_idx" ON "cookidoo_account" USING btree ("spaceUuid");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "deadline" ADD COLUMN "googleEventId" text;
ALTER TABLE "deadline" ADD COLUMN "updatedAt" timestamp without time zone;
ALTER TABLE "deadline" ADD COLUMN "googleSyncedAt" timestamp without time zone;
ALTER TABLE "deadline" ADD COLUMN "deletedInGoogleAt" timestamp without time zone;
--
-- ACTION ALTER TABLE
--
ALTER TABLE "household" ADD COLUMN "googleCalendarId" text;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "household_mailbox" (
    "id" bigserial PRIMARY KEY,
    "spaceUuid" uuid NOT NULL,
    "code" text NOT NULL,
    "ownerUserId" uuid NOT NULL,
    "trustedSenders" json NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "household_mailbox_space_idx" ON "household_mailbox" USING btree ("spaceUuid");
CREATE UNIQUE INDEX "household_mailbox_code_idx" ON "household_mailbox" USING btree ("code");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "inbox_document" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "kind" text NOT NULL,
    "status" text NOT NULL,
    "sender" text NOT NULL,
    "subject" text NOT NULL,
    "receivedAt" timestamp without time zone NOT NULL,
    "bodyText" text,
    "title" text,
    "amount" bigint,
    "currency" text,
    "dueOn" timestamp without time zone,
    "issuedOn" timestamp without time zone,
    "category" text,
    "deadlineType" text,
    "savedId" uuid,
    "messageId" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "inbox_document_received_idx" ON "inbox_document" USING btree ("receivedAt");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "shopping_item" ADD COLUMN "cookidooId" text;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "inbox_document"
    ADD CONSTRAINT "inbox_document_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR domownik
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('domownik', '20261206224126590', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261206224126590', "timestamp" = now();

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
