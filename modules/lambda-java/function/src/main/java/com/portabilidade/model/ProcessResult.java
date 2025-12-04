package com.portabilidade.model;

public class ProcessResult {
    private String status;
    private String id;
    private String saldo;
    private String resultado;
    private String reason;

    public ProcessResult() {}

    public static ProcessResult success(String id, String saldo, String resultado) {
        ProcessResult r = new ProcessResult();
        r.status = "SUCCESS";
        r.id = id;
        r.saldo = saldo;
        r.resultado = resultado;
        return r;
    }

    public static ProcessResult skipped(String reason) {
        ProcessResult r = new ProcessResult();
        r.status = "SKIPPED";
        r.reason = reason;
        return r;
    }

    // Getters e Setters
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    public String getSaldo() { return saldo; }
    public void setSaldo(String saldo) { this.saldo = saldo; }
    public String getResultado() { return resultado; }
    public void setResultado(String resultado) { this.resultado = resultado; }
    public String getReason() { return reason; }
    public void setReason(String reason) { this.reason = reason; }
}