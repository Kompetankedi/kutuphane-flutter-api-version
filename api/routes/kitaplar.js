// routes/kitaplar.js
const express = require('express');
const router = express.Router();
const { poolPromise, sql } = require('../db'); 

// --- GET (READ) - Tüm Kitapları Çekme (TrRoman ve YabanciRoman) ---
// Bu endpoint, ödünç verme ekranındaki KitapID seçimi için kullanılır.
router.get('/', async (req, res) => {
    try {
        const pool = await poolPromise;
        
        // TrRoman'dan çekme
        const trRomanQuery = `SELECT id, KitapAdi, KitapYazar, KitapNo, 'Türkçe' as Tur FROM dbo.TrRoman`;
        const trRomanResult = await pool.request().query(trRomanQuery);

        // YabanciRoman'dan çekme
        const yabanciRomanQuery = `SELECT id, KitapAdi, KitapYazar, KitapNo, 'Yabancı' as Tur FROM dbo.YabanciRoman`;
        const yabanciRomanResult = await pool.request().query(yabanciRomanQuery);

        // İki listeyi birleştirme
        const allBooks = [...trRomanResult.recordset, ...yabanciRomanResult.recordset];
        
        // Ödünç alma ekranında görüntülemek için gerekli veriyi formatla
        const formattedBooks = allBooks.map(book => ({
            id: book.id,
            kitapAdi: book.KitapAdi,
            kitapYazar: book.KitapYazar,
            kitapNo: book.KitapNo,
            tur: book.Tur,
            // Flutter Dropdown'da görünecek birleştirilmiş metin
            displayText: `[${book.Tur}] ${book.KitapAdi} (${book.KitapYazar} - No: ${book.KitapNo})`
        }));
        
        res.json(formattedBooks);

    } catch (err) {
        res.status(500).send({ message: "Kitap listesi çekilirken hata oluştu.", error: err.message });
    }
});

module.exports = router;