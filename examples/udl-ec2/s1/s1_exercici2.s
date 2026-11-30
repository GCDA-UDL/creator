# ----------------------------------------------------------------------------------------------
# S1 · Exercici 2 — Execució pas a pas de l'Exemple 4 (fragment; context t0 = 12, t1 = 10 afegit)
# Font: Sessió Pràctiques 1 · Sessió de pràctiques 1: Introducció a CREATOR i Conceptes Generals de l’Arquitectura RISC-V · Exercici 2. Execució pas a pas de l’exemple pràctic 4.
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, and, andi, ecall, or, ori, xor, xori
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-s1» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-s1&example=s1x2
# ----------------------------------------------------------------------------------------------
.text
main:
    li t0, 12           # context UdL: valors de l'Exemple 4
    li t1, 10

and t2, t0, t1

or t3, t0, t1

xor t4, t0, t1

andi t5, t0, 4

ori t6, t0, 2

xori t1, t0, 4
    li a7, 10
    ecall
