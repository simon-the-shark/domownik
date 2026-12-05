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
CREATE TABLE "calendar_event" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "title" text NOT NULL,
    "startsAt" timestamp without time zone NOT NULL,
    "endsAt" timestamp without time zone,
    "allDay" boolean NOT NULL,
    "place" text,
    "notes" text,
    "memberId" uuid,
    "googleEventId" text,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "cook_log" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "recipeId" uuid NOT NULL,
    "cookedOn" timestamp without time zone NOT NULL,
    "cookedBy" uuid,
    "rating" bigint
);

-- Indexes
CREATE INDEX "cook_log_recipe_idx" ON "cook_log" USING btree ("recipeId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "deadline" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "title" text NOT NULL,
    "type" text NOT NULL,
    "dueOn" timestamp without time zone NOT NULL,
    "memberId" uuid,
    "repeat" text NOT NULL,
    "notes" text,
    "doneAt" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "expense" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "title" text NOT NULL,
    "store" text,
    "amount" bigint NOT NULL,
    "originalAmount" bigint,
    "currency" text NOT NULL,
    "category" text NOT NULL,
    "spentOn" timestamp without time zone NOT NULL,
    "payerId" uuid,
    "split" text NOT NULL,
    "shareA" bigint NOT NULL,
    "shareB" bigint NOT NULL,
    "notes" text,
    "recurringChargeId" uuid,
    "createdBy" uuid,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "expense_spent_on_idx" ON "expense" USING btree ("spentOn");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "household" ADD COLUMN "spaceUuid" uuid;
ALTER TABLE "household" ADD COLUMN "ratioA" bigint NOT NULL DEFAULT 5000;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "household_invite" (
    "id" bigserial PRIMARY KEY,
    "code" text NOT NULL,
    "spaceUuid" uuid NOT NULL,
    "createdBy" uuid NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "usedBy" uuid
);

-- Indexes
CREATE UNIQUE INDEX "household_invite_code_idx" ON "household_invite" USING btree ("code");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "ingredient" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "recipeId" uuid NOT NULL,
    "name" text NOT NULL,
    "quantity" double precision,
    "unit" text,
    "section" text,
    "position" bigint NOT NULL
);

-- Indexes
CREATE INDEX "ingredient_recipe_idx" ON "ingredient" USING btree ("recipeId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "medicine" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "name" text NOT NULL,
    "kind" text NOT NULL,
    "substance" text,
    "strength" text,
    "expiresOn" timestamp without time zone,
    "quantity" text,
    "location" text,
    "memberId" uuid,
    "notes" text,
    "prescriptionExpiresOn" timestamp without time zone,
    "nextPurchaseOn" timestamp without time zone,
    "earliestPurchaseOn" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "medicine_purchase" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "medicineId" uuid NOT NULL,
    "purchasedOn" timestamp without time zone NOT NULL,
    "quantity" text,
    "coverageDays" bigint NOT NULL,
    "purchasedBy" uuid
);

-- Indexes
CREATE INDEX "medicine_purchase_medicine_idx" ON "medicine_purchase" USING btree ("medicineId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "member" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "userId" uuid NOT NULL,
    "name" text NOT NULL,
    "slot" text NOT NULL,
    "joinedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "member_user_idx" ON "member" USING btree ("userId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "recipe" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "title" text NOT NULL,
    "servings" bigint NOT NULL,
    "totalMinutes" bigint,
    "source" text,
    "sourceUrl" text,
    "tags" text NOT NULL,
    "notes" text,
    "favorite" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "recipe_step" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "recipeId" uuid NOT NULL,
    "text" text NOT NULL,
    "position" bigint NOT NULL
);

-- Indexes
CREATE INDEX "recipe_step_recipe_idx" ON "recipe_step" USING btree ("recipeId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "recurring_charge" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "title" text NOT NULL,
    "amount" bigint NOT NULL,
    "dayOfMonth" bigint NOT NULL,
    "category" text NOT NULL,
    "payerId" uuid,
    "split" text NOT NULL,
    "customRatioA" bigint,
    "variable" boolean NOT NULL,
    "active" boolean NOT NULL,
    "lastCreatedMonth" text,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "settlement" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "month" text NOT NULL,
    "balanceA" bigint NOT NULL,
    "ratioA" bigint NOT NULL,
    "closedAt" timestamp without time zone NOT NULL,
    "transferredAt" timestamp without time zone
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "shopping_item" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "name" text NOT NULL,
    "quantity" double precision,
    "unit" text,
    "section" text NOT NULL,
    "source" text NOT NULL,
    "sourceLabel" text,
    "addedBy" uuid,
    "checkedBy" uuid,
    "checkedAt" timestamp without time zone,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "store" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "name" text NOT NULL,
    "sectionOrder" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "task" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "title" text NOT NULL,
    "notes" text,
    "ownerId" uuid,
    "dueOn" timestamp without time zone,
    "repeat" text NOT NULL,
    "createdBy" uuid,
    "doneAt" timestamp without time zone,
    "doneBy" uuid,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "task_suggestion" (
    "id" uuid PRIMARY KEY DEFAULT gen_random_uuid_v7(),
    "spaceId" bigint,
    "taskId" uuid NOT NULL,
    "kind" text NOT NULL,
    "requestedBy" uuid NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "resolvedAt" timestamp without time zone,
    "accepted" boolean
);

-- Indexes
CREATE INDEX "task_suggestion_task_idx" ON "task_suggestion" USING btree ("taskId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "calendar_event"
    ADD CONSTRAINT "calendar_event_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "cook_log"
    ADD CONSTRAINT "cook_log_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "deadline"
    ADD CONSTRAINT "deadline_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "expense"
    ADD CONSTRAINT "expense_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "ingredient"
    ADD CONSTRAINT "ingredient_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "medicine"
    ADD CONSTRAINT "medicine_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "medicine_purchase"
    ADD CONSTRAINT "medicine_purchase_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "member"
    ADD CONSTRAINT "member_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "recipe"
    ADD CONSTRAINT "recipe_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "recipe_step"
    ADD CONSTRAINT "recipe_step_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "recurring_charge"
    ADD CONSTRAINT "recurring_charge_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "settlement"
    ADD CONSTRAINT "settlement_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "shopping_item"
    ADD CONSTRAINT "shopping_item_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "store"
    ADD CONSTRAINT "store_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "task"
    ADD CONSTRAINT "task_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "task_suggestion"
    ADD CONSTRAINT "task_suggestion_fk_0"
    FOREIGN KEY("spaceId")
    REFERENCES "offline_sync_spaces"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR domownik
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('domownik', '20261205010015889', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261205010015889', "timestamp" = now();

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
