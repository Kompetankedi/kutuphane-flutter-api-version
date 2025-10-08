// db.js
require('dotenv').config();

const sql = require('mssql');

const config = {
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    server: process.env.DB_SERVER, 
    database: process.env.DB_DATABASE,
    port: parseInt(process.env.DB_PORT),
    options: {
        // SQL Server'ın sertifikasını doğrulama (genellikle geliştirme ortamında 'false' yapılır)
        trustServerCertificate: true, 
        // Veritabanı bağlantısının bekleme süresi
        enableArithAbort: true
        
    }
};

// Veritabanı havuzu (pool) oluşturuyoruz. Bu, bağlantıları yönetir ve performansı artırır.
const poolPromise = new sql.ConnectionPool(config)
    .connect()
    .then(pool => {
        console.log('MSSQL veritabanına başarıyla bağlanıldı.');
        return pool;
    })
    .catch(err => {
        console.error('MSSQL bağlantı hatası:', err);
    });

module.exports = {
    sql,
    poolPromise
};