// routes/odunc.js
const express = require('express');
const router = express.Router();
const { poolPromise, sql } = require('../db'); 

const TABLE_NAME = 'dbo.Oislemler';

// --- GET (READ) - Tüm Kayıtları Çekme ---
router.get('/', async (req, res) => {
    try {
        const pool = await poolPromise;
        // Tüm kayıtları çekme
        const result = await pool.request().query(`SELECT * FROM ${TABLE_NAME}`);
        res.json(result.recordset);
    } catch (err) {
        res.status(500).send({ message: "Ödünç kayıtları çekilirken hata oluştu.", error: err.message });
    }
});

// --- POST (CREATE) - Yeni Ödünç Kaydı Ekleme ---
router.post('/', async (req, res) => {
    // NOT: Request body'deki isimler Flutter/Client'tan gelen isimlendirmeyi yansıtır.
    // SQL sorgusunda ise tablo sütun adlarını kullanmalıyız.
    const { OgrenciIsim, OgrenciSinif, KitapAdi, KitapID, AlinmaTarihi, IadeTarihi, AlindiMi } = req.body;

    // Temel alan kontrolü
    if (!OgrenciIsim || !KitapID || !AlinmaTarihi || AlindiMi === undefined) {
        return res.status(400).send({ message: "Eksik temel ödünç parametreleri var (OgrenciIsim, KitapID, AlinmaTarihi, AlindiMi)." });
    }

    try {
        const pool = await poolPromise;

        // IadeTarihi ve KitapAdi null olabilir.
        const iadeTarihiValue = IadeTarihi ? IadeTarihi : null; // Şemanızdaki nvarchar'a uygun
        const kitapAdiValue = KitapAdi ? KitapAdi : null;

        const result = await pool.request()
            .input('oIsim', sql.NVarChar(255), OgrenciIsim)
            .input('oSinif', sql.NVarChar(255), OgrenciSinif)
            .input('oKitap', sql.NVarChar(255), kitapAdiValue)
            .input('oKitapID', sql.Int, KitapID)
            .input('oAlinmaTarih', sql.NVarChar(255), AlinmaTarihi) // Şemanıza göre nvarchar
            .input('oIadeTarih', sql.NVarChar(255), iadeTarihiValue) // Şemanıza göre nvarchar
            .input('oAlindiMi', sql.NVarChar(255), AlindiMi)
            .query(`INSERT INTO ${TABLE_NAME} (Oisim, Osinif, Okitap, Okitapid, Oalinmatarihi, OiadeTarih, Oalındımı)
                    OUTPUT INSERTED.id
                    VALUES (@oIsim, @oSinif, @oKitap, @oKitapID, @oAlinmaTarih, @oIadeTarih, @oAlindiMi)`);

        res.status(201).json({ id: result.recordset[0].id, message: "Ödünç kaydı başarıyla oluşturuldu." });

    } catch (err) {
        console.error("Hata:", err);
        res.status(500).send({ message: "Ödünç kaydı eklenirken hata oluştu.", error: err.message });
    }
});

// --- PUT (UPDATE) - Kayıt Güncelleme ---
router.put('/:id', async (req, res) => {
    const { id } = req.params;
    const { OgrenciIsim, OgrenciSinif, KitapAdi, KitapID, AlinmaTarihi, IadeTarihi, AlindiMi } = req.body;

    if (!OgrenciIsim || !KitapID || !AlinmaTarihi || AlindiMi === undefined) {
        return res.status(400).send({ message: "Eksik temel ödünç parametreleri var." });
    }

    try {
        const pool = await poolPromise;
        const iadeTarihiValue = IadeTarihi ? IadeTarihi : null;
        const kitapAdiValue = KitapAdi ? KitapAdi : null;

        const result = await pool.request()
            .input('id', sql.Int, id)
            .input('oIsim', sql.NVarChar(255), OgrenciIsim)
            .input('oSinif', sql.NVarChar(255), OgrenciSinif)
            .input('oKitap', sql.NVarChar(255), kitapAdiValue)
            .input('oKitapID', sql.Int, KitapID)
            .input('oAlinmaTarih', sql.NVarChar(255), AlinmaTarihi)
            .input('oIadeTarih', sql.NVarChar(255), iadeTarihiValue)
            .input('oAlindiMi', sql.NVarChar(255), AlindiMi)
            .query(`UPDATE ${TABLE_NAME}
                    SET Oisim = @oIsim, Osinif = @oSinif, Okitap = @oKitap, Okitapid = @oKitapID,
                        Oalinmatarihi = @oAlinmaTarih, OiadeTarih = @oIadeTarih, Oalındımı = @oAlindiMi
                    WHERE id = @id`);

        if (result.rowsAffected[0] === 0) {
            return res.status(404).send({ message: "Güncellenecek ödünç kaydı bulunamadı." });
        }
            
        res.status(200).send({ message: `${id} ID'li ödünç kaydı başarıyla güncellendi.` });

    } catch (err) {
        res.status(500).send({ message: "Ödünç kaydı güncellenirken hata oluştu.", error: err.message });
    }
});

// --- DELETE - Kayıt Silme ---
router.delete('/:id', async (req, res) => {
    const { id } = req.params;
    
    try {
        const pool = await poolPromise;
        const result = await pool.request()
            .input('id', sql.Int, id)
            .query(`DELETE FROM ${TABLE_NAME} WHERE id = @id`);

        if (result.rowsAffected[0] === 0) {
            return res.status(404).send({ message: "Silinecek ödünç kaydı bulunamadı." });
        }
            
        res.status(200).send({ message: `${id} ID'li ödünç kaydı başarıyla silindi.` });
        
    } catch (err) {
        res.status(500).send({ message: "Ödünç kaydı silinirken hata oluştu.", error: err.message });
    }
});


module.exports = router;