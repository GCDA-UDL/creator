# ----------------------------------------------------------------------------------------------
# S3 · Exercici 3 (dades) — Dades de partida: vector d'enters a recórrer i modificar
# Font: Sessió Pràctiques 3 · Exercici 3. Recorregut i modificació d'un vector d'enters · Exemple pràctic 4. Bucle amb accés a memòria per recòrrer una cadena de text
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-s3» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s3&example=s3x3
# ----------------------------------------------------------------------------------------------
.data
vector: .word 3, 7, 10, 15, 20
.text
main:

    li a7, 10
    ecall
