# ----------------------------------------------------------------------------------------------
# S3 · Exemple 4 — Bucle sobre una cadena de text (lbu, punter + 1)
# Font: Sessió Pràctiques 3 · Sessió de pràctiques 3: Control de Flux i Aritmètica de Punters · Exemple pràctic 4. Bucle amb accés a memòria per recòrrer una cadena de text
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, beq, ecall, lbu
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3e4
# ----------------------------------------------------------------------------------------------
.data
text: .asciz "RISC-V"     # Cadena acabada en 0x00

.text
main:
    la   t0, text         # t0 = punter lectura (adreça inicial)
    li   t1, 0            # t1 = comptador de caràcters

loop:
    lbu  t2, 0(t0)        # Llegeix 1 byte (sense signe)
    beq  t2, zero, end    # Si és '\0' (0x00), hem acabat

    addi t1, t1, 1        # Incrementa el comptador (+1)
    addi t0, t0, 1        # Avança punter (+1 byte)
    j    loop

end:
    # t1 = 6 (nombre de caràcters de la cadena)
    li   a7, 10
    ecall
