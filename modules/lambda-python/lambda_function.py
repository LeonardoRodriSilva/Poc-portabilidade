import json
import boto3
from decimal import Decimal
from datetime import datetime
import os

# Pega o nome da tabela das variáveis de ambiente
table_name = os.environ.get('DYNAMODB_TABLE', 'poc-inss-portabilidade-dev')

dynamodb = boto3.resource('dynamodb')
table = dynamodb.Table(table_name)

def lambda_handler(event, context):
    linha = event.get('linha', '').strip()

    print(f"DEBUG - Linha recebida: '{linha}'")
    print(f"DEBUG - Tamanho: {len(linha)}")
    print(f"DEBUG - Repr: {repr(linha)}")

    if not linha or linha.startswith('H') or linha.startswith('T'):
        return {"status": "SKIPPED", "reason": "Header/Trailer"}

    if not linha.startswith('D'):
        return {"status": "SKIPPED", "reason": "Não é linha de detalhe"}

    try:
        id_beneficio = linha[1:12].strip() if len(linha) > 12 else linha[1:].strip()
        bco_origem   = linha[12:15].strip() if len(linha) > 15 else ''
        bco_destino  = linha[15:18].strip() if len(linha) > 18 else ''
        valor_str    = linha[18:].strip() if len(linha) > 18 else '0'

        print(f"Parsed - Beneficio: '{id_beneficio}', Origem: '{bco_origem}', Destino: '{bco_destino}', Valor: '{valor_str}'")

        saldo = Decimal(valor_str) / 100
        status = "APROVADO" if saldo > 200 else "REJEITADO_VALOR_BAIXO"

        table.put_item(Item={
            'id_beneficios': id_beneficio,
            'banco_origem': bco_origem,
            'banco_destino': bco_destino,
            'saldo_devedor': saldo,
            'status_processamento': status,
            'data_processamento': str(datetime.now())
        })

        return {
            "status": "SUCCESS",
            "id": id_beneficio,
            "saldo": str(saldo),
            "resultado": status
        }

    except Exception as e:
        print(f"ERRO: {str(e)}")
        raise Exception(f"Erro ao processar - Detalhe: {str(e)}")