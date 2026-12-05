package config

import (
	"log"
)

type Config struct {
	DatabaseURL string
	Port        string
	CORSOrigins string // comma-separated, "*" allows all
	Timezone    string // civil timezone used for "today" (cycle/balance)
}

func Load() Config {
	cfg := Config{
		DatabaseURL: Get("DATABASE_URL"),
		Port:        Get("PORT"),
		CORSOrigins: Get("CORS_ORIGINS"),
		Timezone:    Get("APP_TIMEZONE"),
	}
	if cfg.DatabaseURL == "" {
		log.Fatal("DATABASE_URL is not set")
	}
	if cfg.Port == "" {
		cfg.Port = "8080"
	}
	if cfg.CORSOrigins == "" {
		cfg.CORSOrigins = "*"
	}
	if cfg.Timezone == "" {
		cfg.Timezone = "Asia/Jakarta"
	}
	return cfg
}
