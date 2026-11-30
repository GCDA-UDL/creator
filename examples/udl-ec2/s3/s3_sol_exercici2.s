# ----------------------------------------------------------------------------------------------
# S3 · Solució Exercici 2 — Suma dels nombres parells
# Font: Sessió Pràctiques 3 · Exercici 4. Recorregut i modificació d'una cadena de text · Solució de l'exercici 2. Suma dels nombres parells
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, beq, blt, ecall, sw
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3x2sol
# ----------------------------------------------------------------------------------------------
.data
suma: .word 0

.text
main:
    li   t0, 0              # t0 = comptador
    li   t1, 10             # t1 = límit
    li   t2, 0              # t2 = acumulador

bucle_while:
    blt  t1, t0, fi_while   # Si t0 > 10, acabem

    add  t2, t2, t0         # Acumula el nombre actual
    addi t0, t0, 2          # Avança al següent parell
    j    bucle_while

fi_while:
    la   t3, suma
    sw   t2, 0(t3)          # Guarda el resultat

    li   a7, 10
    ecall
