# ----------------------------------------------------------------------------------------------
# Diapositiva 28 — Estructures iteratives (bucles) · add, addi, auipc, beq, bge, ecall, lb
# Font: CREATOR-V2.pptx · Slide 28: ESTRUCTURES ITERATIVES (BUCLES)
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: add, addi, auipc, beq, bge, ecall, lb
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t28
# ----------------------------------------------------------------------------------------------
.data
max: .byte 5
.text
main:
la   t0, max
lb   t0, 0(t0)           # t0 = 5 (límit)
li   t1, 0               # t1 = 0 (comptador)
li   a0, 0               # a0 = 0 (acumulador)
while:
bge  t1, t0, end_while   # Si t1 >= t0, surt del bucle
add  a0, a0, t1          # Cos: a0 += t1
addi t1, t1, 1           # Pas: t1++
j    while               # Torna a avaluar
end_while:
# Exactament 4 parts:
li   t0, 0               # 1. Inicialització (i = 0)
li   t1, 10              #    Límit N = 10
for_loop:
bge  t0, t1, end_for     # 2. Condició de sortida (i >= N)
# --- 3. Cos del bucle aquí ---
addi t0, t0, 1           # 4. Increment (i++) i salt
j    for_loop
end_for:
    li a7, 10
    ecall
