/*
 * TungTunning - Sentsoreen datuak jasotzeko zerbitzaria (server-side)
 *
 * Arduino-k HTTP POST bidez bidaltzen dituen datuak jasotzen ditu eta
 * MongoDB-n gordetzen ditu. Hau da errubrikako PROG atalaren "zerbitzari
 * aldeko ataza": sentsoreek bidalitako datuak jaso eta DBan gorde.
 *
 * Exekutatzeko:  npm install  &&  node zerbitzaria.js
 */

const express = require('express');
const { MongoClient } = require('mongodb');

// ---- Konfigurazioa ----
const ATAKA = 3000;
const MONGO_URL = 'mongodb://192.168.71.245:27017';   // VM 106 (MongoDB)
const DB_IZENA = 'tungtunning';
const BILDUMA = 'sentsoreak';

const app = express();
app.use(express.json());

let bilduma;

// Datuak jaso (Arduino -> POST /datuak)
app.post('/datuak', async (req, res) => {
  const { tenperatura, hezetasuna, soinua, mugimendua } = req.body;

  // Balidazioa: lau datuak etorri behar dira
  if (tenperatura == null || hezetasuna == null ||
      soinua == null || mugimendua == null) {
    return res.status(400).json({ errorea: 'Datuak falta dira' });
  }

  const dokumentua = {
    tenperatura: Number(tenperatura),
    hezetasuna:  Number(hezetasuna),
    soinua:      Number(soinua),
    mugimendua:  Boolean(mugimendua),
    data:        new Date()
  };

  try {
    await bilduma.insertOne(dokumentua);
    console.log('Gordeta:', dokumentua);
    res.status(201).json({ egoera: 'ok' });
  } catch (e) {
    console.error('MongoDB errorea:', e.message);
    res.status(500).json({ errorea: 'DBan ezin gorde' });
  }
});

// Azken neurketak ikusteko (kontrol-panela)
app.get('/azkenak', async (req, res) => {
  const datuak = await bilduma.find().sort({ data: -1 }).limit(20).toArray();
  res.json(datuak);
});

async function abiarazi() {
  const bezeroa = new MongoClient(MONGO_URL);
  await bezeroa.connect();
  bilduma = bezeroa.db(DB_IZENA).collection(BILDUMA);
  console.log('MongoDB-ra konektatuta:', MONGO_URL);
  app.listen(ATAKA, () => console.log('Zerbitzaria martxan:', ATAKA, 'atakan'));
}

abiarazi().catch(err => {
  console.error('Ezin izan da abiarazi:', err.message);
  process.exit(1);
});
