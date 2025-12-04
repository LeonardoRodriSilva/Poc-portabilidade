package com.portabilidade;

import com.amazonaws.services.lambda.runtime.Context;
import com.amazonaws.services.lambda.runtime.RequestHandler;
import com.portabilidade.model.ProcessResult;
import com.portabilidade.service.PortabilidadeService;
import lombok.extern.slf4j.Slf4j;

import java.util.Map;

@Slf4j  // ← Lombok cria o logger automaticamente!
public class ProcessLineHandler implements RequestHandler<Map<String, String>, ProcessResult> {

    private final PortabilidadeService service;

    public ProcessLineHandler() {
        this.service = new PortabilidadeService();
    }

    @Override
    public ProcessResult handleRequest(Map<String, String> input, Context context) {
        try {
            var linha = input.get("linha");

            if (linha != null) {
                linha = linha.strip();
            }

            log.debug("Linha recebida: '{}' (tamanho: {})", linha, linha != null ? linha.length() : 0);

            if (linha == null || linha.isEmpty()) {
                return ProcessResult.skipped("Linha vazia");
            }

            return switch (linha.charAt(0)) {
                case 'H', 'T' -> {
                    log.info("Pulando Header/Trailer");
                    yield ProcessResult.skipped("Header/Trailer");
                }
                case 'D' -> service.processLine(linha);
                default -> {
                    log.warn("Tipo de linha desconhecido: {}", linha.charAt(0));
                    yield ProcessResult.skipped("Tipo desconhecido");
                }
            };

        } catch (Exception e) {
            log.error("Erro ao processar linha", e);
            throw new RuntimeException("Erro ao processar linha", e);
        }
    }
}