const mysql = require('mysql2/promise');
require('dotenv').config();

const pool = mysql.createPool({
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'app_user',
    password: process.env.DB_PASSWORD || 'app_password_123',
    database: process.env.DB_NAME || 'libreria_db',
    charset: 'utf8mb4',
    waitForConnections: true,
    connectionLimit: 10,
    queueLimit: 0,
    enableKeepAlive: true,
    keepAliveInitialDelay: 0
});

// Verificar conexión
pool.getConnection()
    .then(connection => {
        console.log('MySQL conectado correctamente');
        connection.release();
    })
    .catch(err => {
        console.error('Error conectando a MySQL:', err.message);
    });

module.exports = pool;
