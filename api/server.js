// server.js (GÜNCELLENMİŞ - Rota Yolları Düzeltildi)
const express = require('express');
const cors = require('cors');

// db.js'den bağlantı havuzunu (poolPromise) al.
const { poolPromise } = require('./db'); 

// Yönlendiricileri içe aktarırken routes klasörünü belirtiyoruz
const trRomanRouter = require('./routes/trRoman'); 
const yabanciRomanRouter = require('./routes/yabanciRoman'); 
const oduncRouter = require('./routes/odunc');
const kitaplarRouter = require('./routes/kitaplar'); // Ödünç için tüm kitap listesi

const app = express();
const port = 5000; 

// Middleware'ler
app.use(cors());
app.use(express.json());

// --- API YÖNLENDİRİCİLERİ ---
const router = express.Router();

// 0. BAĞLANTI TEST ENDPOINT'i 
// db.js'den gelen poolPromise'ı kullanarak bağlantıyı test et.
router.get('/test', async (req, res) => {
    try {
        await poolPromise; // Bağlantı başarılıysa hata fırlatmaz
        res.status(200).send({ message: 'API aktif ve veritabanı bağlantısı başarılı.' });
    } catch (err) {
        console.error('API Test Hatası:', err);
        res.status(500).send({ message: 'API aktif, ancak veritabanı bağlantısı başarısız.', error: err.message });
    }
});

// Tüm tablolar için yönlendiricileri Express uygulamasına bağlama
app.use('/api/trroman', trRomanRouter); 
app.use('/api/yabanciroman', yabanciRomanRouter); 
app.use('/api/odunc', oduncRouter); 
app.use('/api/kitaplar', kitaplarRouter); 

// Ana /api yolu için router'ı kullan
app.use('/api', router); 

// Uygulamayı belirtilen portta dinlemeye başla
app.listen(port, () => {
    console.log(`Express API sunucusu http://localhost:${port} adresinde çalışıyor...`);
});

// Hata işleme: Bağlantı hatasını dinle
poolPromise.catch(err => {
    console.error('Kritik Hata: Veritabanı bağlantısı kurulamadı. Uygulama kapatılıyor.', err);
});