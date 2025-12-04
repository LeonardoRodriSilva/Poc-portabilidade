package com.portabilidade.service;

import com.portabilidade.model.ProcessResult;
import lombok.extern.slf4j.Slf4j;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.dynamodb.DynamoDbClient;
import software.amazon.awssdk.services.dynamodb.model.AttributeValue;
import software.amazon.awssdk.services.dynamodb.model.PutItemRequest;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Instant;
import java.util.Map;

@Slf4j  // ← Logger automático!
public class PortabilidadeService {

    private static final BigDecimal VALOR_MINIMO = new BigDecimal("200.00");
    private final DynamoDbClient dynamoDB;
    private final String tableName;

    public PortabilidadeService() {
        String region = System.getenv().getOrDefault("AWS_REGION", "us-east-1");
        this.tableName = System.getenv().getOrDefault("DYNAMODB_TABLE", "poc-inss-portabilidade-hlg");

        log.info("Inicializando PortabilidadeService - Região: {}, Tabela: {}", region, tableName);

        this.dynamoDB = DynamoDbClient.builder()
                .region(Region.of(region))
                .build();
    }

    public ProcessResult processLine(String linha) {
        try {
            var data = parseLinha(linha);

            log.info("Parsed - ID: '{}', Origem: '{}', Destino: '{}', Valor: '{}'",
                    data.id(), data.origem(), data.destino(), data.valor());

            BigDecimal saldo = new BigDecimal(data.valor())
                    .divide(new BigDecimal("100"), 2, RoundingMode.HALF_UP);

            String status = saldo.compareTo(VALOR_MINIMO) > 0 ? "APROVADO" : "REJEITADO_VALOR_BAIXO";

            log.debug("Saldo calculado: R$ {}, Status: {}", saldo, status);

            var item = Map.of(
                    "id_beneficios", AttributeValue.builder().s(data.id()).build(),
                    "banco_origem", AttributeValue.builder().s(data.origem()).build(),
                    "banco_destino", AttributeValue.builder().s(data.destino()).build(),
                    "saldo_devedor", AttributeValue.builder().n(saldo.toString()).build(),
                    "status_processamento", AttributeValue.builder().s(status).build(),
                    "data_processamento", AttributeValue.builder().s(Instant.now().toString()).build()
            );

            dynamoDB.putItem(PutItemRequest.builder()
                    .tableName(tableName)
                    .item(item)
                    .build());

            log.info("✅ Gravado com sucesso: {} - {}", data.id(), status);

            return ProcessResult.success(data.id(), saldo.toString(), status);

        } catch (Exception e) {
            log.error("❌ Erro ao processar linha: {}", linha, e);
            throw new RuntimeException("Erro ao processar linha", e);
        }
    }

    // Record (Java 14+)
    private record LinhaData(String id, String origem, String destino, String valor) {}

    private LinhaData parseLinha(String linha) {
        if (linha.length() < 31) {
            log.error("Linha com tamanho inválido: {} chars (esperado: 31+)", linha.length());
            throw new IllegalArgumentException(
                    String.format("Linha inválida: %d chars", linha.length())
            );
        }

        return new LinhaData(
                linha.substring(1, 12).trim(),
                linha.substring(12, 15).trim(),
                linha.substring(15, 18).trim(),
                linha.substring(18, 31).trim()
        );
    }
}