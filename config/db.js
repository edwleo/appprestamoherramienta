const mysql = require("mysql2/promise");
require("dotenv").config();

/*
waitForConnections: determina cómo se comporta el pool cuando se solicita una conexión, sino hay conexiones disponibles,
el pool pondrá en cola la solicitud de conexión. Si es false y no hay conexiones, el pool retornará un error.

queueLimit: número máximo de solicitudes de conexión que se pueden poner en cola antes de que el pool comience a rechazar 
nuevas solicitudes. Si es 0, no hay límite en la cantidad de solicitudes en cola.

timezone: establece la zona horaria para las conexiones. Esto es importante para asegurarse de que las 
fechas y horas se manejen correctamente, especialmente si tu aplicación se ejecuta en una zona horaria 
diferente a la del servidor de la base de datos.
*/

const pool = mysql.createPool({
  host: process.env.DB_HOST || "localhost",
  user: process.env.DB_USER || "root",
  password: process.env.DB_PASSWORD || "",
  database: process.env.DB_NAME || "productos_db",
  port: process.env.DB_PORT || 3306,
  waitForConnections: true,
  connectionLimit: 10,
  queueLimit: 0,
  timezone: "-05:00",
});

//IIFE (Expresión de función inmediatamente invocada) para verificar la conexión al iniciar el servidor
// Verificar la conexión al iniciar
(async () => {
  try {
    const conn = await pool.getConnection(); //Solicita una conexión prestada
    console.log("Conexión a MySQL establecida correctamente");
    conn.release(); //Devuelves la conexión al pool para que esté disponible para otras solicitudes
  } catch (err) {
    console.error("Error al conectar con MySQL:", err.message);
  } 
})();

module.exports = pool;
