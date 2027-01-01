import { config } from "dotenv";
import { defineConfig, env } from "prisma/config";

config({
  path: process.env.APP_ENV === "production" ? ".env.production" : ".env",
});

export default defineConfig({
  schema: "prisma/schema.prisma",
  migrations: {
    path: "prisma/migrations",
  },
  datasource: {
    url: env("DATABASE_URL"),
  },
});
