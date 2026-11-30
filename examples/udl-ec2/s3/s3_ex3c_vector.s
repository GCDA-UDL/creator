# ----------------------------------------------------------------------------------------------
# S3 · Exemple 3c — Bucle sobre un vector d'enters (lw, punter + 4)
# Font: Sessió Pràctiques 3 · Sessió de pràctiques 3: Control de Flux i Aritmètica de Punters · Exemple pràctic 3. Bucle amb accés a memòria per recòrrer un vector d’enters
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, beq, ecall, lw
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3e3c
# ----------------------------------------------------------------------------------------------
.data
vector: .word 5, 10, 15   # Vector de 3 enters de 32 bits

.text
main:
    la   t0, vector       # t0 = punter lectura (adreça base)
    li   t1, 3            # t1 = nombre d'elements
    li   t2, 0            # t2 = acumulador de la suma

loop:
    beq  t1, zero, end    # Si no queden elements, hem acabat
    lw   t3, 0(t0)        # Llegeix 1 enter (4 bytes)
    add  t2, t2, t3       # Acumula el valor llegit
    addi t0, t0, 4        # Avança punter (+4 bytes)
    addi t1, t1, -1       # Decrementa elements pendents
    j    loop

end:
    # t2 = 30
    li   a7, 10
    ecall
