-- Seed the two app users. The API resolves display names to users.id
-- (handlers.userIDForName), so these rows must exist before the first write.
INSERT INTO "users" ("name") VALUES ('Noval'), ('Kharin') ON CONFLICT ("name") DO NOTHING;
