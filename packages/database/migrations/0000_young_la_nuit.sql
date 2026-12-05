CREATE TABLE "users" (
	"id" serial PRIMARY KEY NOT NULL,
	"name" text NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "users_name_unique" UNIQUE("name")
);
--> statement-breakpoint
CREATE TABLE "transactions" (
	"id" text PRIMARY KEY NOT NULL,
	"user_id" integer,
	"type" text NOT NULL,
	"amount" bigint NOT NULL,
	"note" text DEFAULT '' NOT NULL,
	"transaction_date" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "transactions_type_check" CHECK ("transactions"."type" IN ('income', 'expense')),
	CONSTRAINT "transactions_amount_check" CHECK ("transactions"."amount" > 0)
);
--> statement-breakpoint
CREATE TABLE "targets" (
	"id" text PRIMARY KEY NOT NULL,
	"name" text DEFAULT '' NOT NULL,
	"target_amount" bigint NOT NULL,
	"deadline" timestamp with time zone NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "targets_amount_check" CHECK ("targets"."target_amount" > 0)
);
--> statement-breakpoint
CREATE TABLE "wishlist" (
	"id" text PRIMARY KEY NOT NULL,
	"user_id" integer,
	"name" text NOT NULL,
	"price" bigint,
	"priority" text DEFAULT 'medium' NOT NULL,
	"notes" text,
	"is_achieved" boolean DEFAULT false NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "wishlist_priority_check" CHECK ("wishlist"."priority" IN ('low', 'medium', 'high'))
);
--> statement-breakpoint
CREATE TABLE "diary" (
	"id" text PRIMARY KEY NOT NULL,
	"user_id" integer,
	"date" timestamp with time zone NOT NULL,
	"content" text NOT NULL,
	"mood" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "diary_mood_check" CHECK ("diary"."mood" IS NULL OR "diary"."mood" IN ('happy','sad','neutral','love','excited','stressed'))
);
--> statement-breakpoint
CREATE TABLE "cycle" (
	"id" integer PRIMARY KEY DEFAULT 1 NOT NULL,
	"last_period_start" text NOT NULL,
	"cycle_length" integer DEFAULT 28 NOT NULL,
	"period_duration" integer DEFAULT 5 NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL,
	CONSTRAINT "cycle_id_single_check" CHECK ("cycle"."id" = 1),
	CONSTRAINT "cycle_length_check" CHECK ("cycle"."cycle_length" BETWEEN 21 AND 35),
	CONSTRAINT "cycle_duration_check" CHECK ("cycle"."period_duration" BETWEEN 2 AND 10)
);
--> statement-breakpoint
ALTER TABLE "transactions" ADD CONSTRAINT "transactions_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "wishlist" ADD CONSTRAINT "wishlist_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
ALTER TABLE "diary" ADD CONSTRAINT "diary_user_id_users_id_fk" FOREIGN KEY ("user_id") REFERENCES "public"."users"("id") ON DELETE set null ON UPDATE no action;--> statement-breakpoint
CREATE INDEX "transactions_user_id_idx" ON "transactions" USING btree ("user_id");--> statement-breakpoint
CREATE INDEX "transactions_transaction_date_idx" ON "transactions" USING btree ("transaction_date");--> statement-breakpoint
CREATE INDEX "transactions_type_idx" ON "transactions" USING btree ("type");--> statement-breakpoint
CREATE INDEX "targets_created_at_idx" ON "targets" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "wishlist_created_at_idx" ON "wishlist" USING btree ("created_at");--> statement-breakpoint
CREATE INDEX "diary_date_idx" ON "diary" USING btree ("date");--> statement-breakpoint
CREATE UNIQUE INDEX "diary_date_day_uniq" ON "diary" USING btree (CAST("date" AT TIME ZONE 'UTC' AS date));