# ----------------------------------------------------------------------------------------------
# S3 · Solució Exercici 3 — Recorregut i modificació d'un vector d'enters
# Font: Sessió Pràctiques 3 · Exercici 4. Recorregut i modificació d'una cadena de text · Solució de l'exercici 3. Recorregut i modificació d'un vector d'enters
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, auipc, beq, ecall, lw, sw
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3x3sol
# ----------------------------------------------------------------------------------------------
.data
vector: .word 3, 7, 10, 15, 20

.text
main:
    la   t0, vector         # t0 = punter al vector
    li   t1, 5              # t1 = elements pendents

loop:
    beq  t1, zero, end      # Si no queden elements, acabem

    lw   t2, 0(t0)          # Llegeix 1 enter (4 bytes)
    addi t2, t2, 1          # Incrementa el valor (+1)
    sw   t2, 0(t0)          # Guarda el valor modificat

    addi t0, t0, 4          # Avança el punter (+4 bytes)
    addi t1, t1, -1         # Decrementa elements pendents
    j    loop

end:
    li   a7, 10
    ecall
