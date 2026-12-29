// ABAP tablolari icin SQLite veritabanini hazirlar
import { SQLiteDatabaseClient } from "@abaplint/database-sqlite";

export async function setup(abap, schemas, insert) {
  const db = new SQLiteDatabaseClient();
  abap.context.databaseConnections["DEFAULT"] = db;
  await db.connect();
  await db.execute(schemas.sqlite);
  await db.execute(insert);
}
