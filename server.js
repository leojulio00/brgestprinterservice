const express = require('express');
const cors = require('cors');
const printer = require('@alexssmusica/node-printer');

const app = express();
const port = 3001;

app.use(cors());
app.use(express.json());

// Rota para verificar o status do servidor
app.get('/status', (req, res) => {
    res.status(200).json({ status: 'Servidor de impressão local está ativo e funcionando!' });
});

// Rota para listar as impressoras disponíveis
app.get('/printers', (req, res) => {
    try {
        const printers = printer.getPrinters().map(p => p.name);
        res.status(200).json(printers);
    } catch (error) {
        console.error("Erro ao listar impressoras:", error);
        res.status(500).json({ error: 'Erro ao buscar a lista de impressoras.', details: error.message });
    }
});

// Rota para enviar um trabalho de impressão
app.post('/print', (req, res) => {
    const { printerName, text } = req.body;

    if (!printerName || !text) {
        return res.status(400).json({ error: 'Nome da impressora e texto são obrigatórios.' });
    }

    try {
        printer.printDirect({
            data: text,
            printer: printerName,
            docname: 'BRGest Print Job',
            type: 'RAW',
            success: function (jobId) {
                res.status(200).json({ message: `Impressão enviada com sucesso. ID do trabalho: ${jobId}` });
            },
            error: function (err) {
                console.error("Erro na impressão:", err);
                res.status(500).json({ error: 'Erro ao enviar o trabalho de impressão.', details: err.message });
            }
        });
    } catch (error) {
        console.error("Erro fatal ao tentar imprimir:", error);
        res.status(500).json({ error: 'Erro fatal ao processar a impressão.', details: error.message });
    }
});

app.listen(port, () => {
    console.log(`Servidor de impressão local rodando em http://localhost:${port}`);
});