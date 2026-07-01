from flask import Flask, jsonify, request
from flask_cors import CORS
import win32print

app = Flask(__name__)
CORS(app)  # Permite requisições do seu frontend

# Rota para verificar o status do servidor
@app.route('/status', methods=['GET'])
def status():
    return jsonify({'status': 'Servidor de impressão local Python está ativo e funcionando!'})

# Rota para listar as impressoras disponíveis
@app.route('/printers', methods=['GET'])
def get_printers():
    try:
        printers = [p[2] for p in win32print.EnumPrinters(win32print.PRINTER_ENUM_LOCAL)]
        return jsonify(printers)
    except Exception as e:
        app.logger.error(f"Erro ao listar impressoras: {e}")
        return jsonify({'error': 'Erro ao buscar a lista de impressoras.', 'details': str(e)}), 500

# Rota para enviar um trabalho de impressão raw
@app.route('/print', methods=['POST'])
def print_raw():
    try:
        data = request.json
        printer_name = data.get('printerName')
        text = data.get('text')

        if not printer_name or not text:
            return jsonify({'error': 'Nome da impressora e texto são obrigatórios.'}), 400

        # Envia os dados raw para a impressora
        h_printer = win32print.OpenPrinter(printer_name)
        try:
            h_job = win32print.StartDocPrinter(h_printer, 1, ("BRGest Print Job", None, "RAW"))
            try:
                win32print.StartPagePrinter(h_printer)
                win32print.WritePrinter(h_printer, text.encode('utf-8'))
                win32print.EndPagePrinter(h_printer)
            finally:
                win32print.EndDocPrinter(h_printer)
        finally:
            win32print.ClosePrinter(h_printer)

        return jsonify({'message': f'Impressão enviada com sucesso para {printer_name}.'}), 200

    except Exception as e:
        app.logger.error(f"Erro na impressão: {e}")
        return jsonify({'error': 'Erro ao enviar o trabalho de impressão.', 'details': str(e)}), 500

if __name__ == '__main__':
    # O servidor Flask roda por padrão na porta 5000
    app.run(debug=True, host='0.0.0.0', port=5000)