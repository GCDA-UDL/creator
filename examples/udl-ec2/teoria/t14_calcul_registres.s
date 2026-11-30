# ----------------------------------------------------------------------------------------------
# Diapositiva 14 — Exemple pràctic de càlcul en registres · add, addi, div, ecall, mul, sub
# Font: CREATOR-V2.pptx · Slide 14: EXEMPLE PRÀCTIC DE CÀLCUL EN REGISTRES
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, div, ecall, mul, sub
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t14
# ----------------------------------------------------------------------------------------------
# Objectiu: Calcular t4 = (a + b) * (c - d) / a
# on a=10 (t0), b=13 (t1), c=45 (t2), d=33 (t3)
.text
main:
li  t0, 10           # a = 10
li  t1, 13           # b = 13
li  t2, 45           # c = 45
li  t3, 33           # d = 33
add t4, t0, t1       # Pas 1: t4 = 10 + 13 = 23
sub t5, t2, t3       # Pas 2: t5 = 45 - 33 = 12
mul t4, t4, t5       # Pas 3: t4 = 23 * 12 = 276
div t4, t4, t0       # Pas 4: t4 = 276 / 10 = 27
    li a7, 10
    ecall
