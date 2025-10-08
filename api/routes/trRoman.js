// routes/trRoman.js
const express = require('express');
const router = express.Router();
const { poolPromise, sql } = require('../db'); // db.js'den hem poolPromise hem de sql objesini al

// TrRoman tablo adı
const TABLE_NAME = 'dbo.TrRoman'; 

// --- 1. GET (READ) - Tüm Kayıtları Çekme ---
router.get('/', async (req, res) => {
    try {
        const pool = await poolPromise;
        const result = await pool.request().query(`SELECT id, KitapAdi, KitapYazar, KitapNo FROM ${TABLE_NAME}`);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send({ message: "Kayıtlar çekilirken hata oluştu.", error: err.message });
    }
});

// --- 2. POST (CREATE) - Yeni Kayıt Ekleme ---
router.post('/', async (req, res) => {
    const { KitapAdi, KitapYazar, KitapNo } = req.body; // Flutter'dan gelen veriler
    
    if (!KitapAdi || !KitapYazar || !KitapNo) {
        return res.status(400).send({ message: "Eksik parametreler var." });
    }

    try {
        const pool = await poolPromise;
        
        // Parametreli sorgu ile SQL Injection önleme
        const result = await pool.request()
            .input('kitapAdi', sql.NVarChar(255), KitapAdi)
            .input('kitapYazar', sql.NVarChar(255), KitapYazar)
            .input('kitapNo', sql.BigInt, KitapNo) 
            .query(`INSERT INTO ${TABLE_NAME} (KitapAdi, KitapYazar, KitapNo) 
                    OUTPUT INSERTED.id 
                    VALUES (@kitapAdi, @kitapYazar, @kitapNo)`);

        // Başarıyla eklenen kaydın ID'sini döndür
        res.status(201).json({ 
            id: result.recordset[0].id, 
            message: "Kitap başarıyla eklendi." 
        });

    } catch (err) {
        res.status(500).send({ message: "Kayıt eklenirken hata oluştu.", error: err.message });
    }
});

// --- 3. PUT (UPDATE) - Kayıt Güncelleme ---
router.put('/:id', async (req, res) => {
    const { id } = req.params; // URL'den gelen ID
    const { KitapAdi, KitapYazar, KitapNo } = req.body;

    if (!KitapAdi || !KitapYazar || !KitapNo) {
        return res.status(400).send({ message: "Eksik parametreler var." });
    }
    
    try {
        const pool = await poolPromise;

        const result = await pool.request()
            .input('id', sql.Int, id)
            .input('kitapAdi', sql.NVarChar(255), KitapAdi)
            .input('kitapYazar', sql.NVarChar(255), KitapYazar)
            .input('kitapNo', sql.BigInt, KitapNo)
            .query(`UPDATE ${TABLE_NAME} 
                    SET KitapAdi = @kitapAdi, KitapYazar = @kitapYazar, KitapNo = @kitapNo 
                    WHERE id = @id`);

        if (result.rowsAffected[0] === 0) {
            return res.status(404).send({ message: "Güncellenecek kayıt bulunamadı." });
        }
            
        res.status(200).send({ message: `${id} ID'li kayıt başarıyla güncellendi.` });

    } catch (err) {
        res.status(500).send({ message: "Kayıt güncellenirken hata oluştu.", error: err.message });
    }
});

// --- 4. DELETE - Kayıt Silme ---
router.delete('/:id', async (req, res) => {
    const { id } = req.params;
    
    try {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('id', sql.Int, id)
            .query(`DELETE FROM ${TABLE_NAME} WHERE id = @id`);

        if (result.rowsAffected[0] === 0) {
            return res.status(404).send({ message: "Silinecek kayıt bulunamadı." });
        }
            
        res.status(200).send({ message: `${id} ID'li kayıt başarıyla silindi.` });
        
    } catch (err) {
        res.status(500).send({ message: "Kayıt silinirken hata oluştu.", error: err.message });
    }
});

module.exports = router;