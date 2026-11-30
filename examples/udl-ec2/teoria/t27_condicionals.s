# ----------------------------------------------------------------------------------------------
# Diapositiva 27 — Traducció d'estructures condicionals · addi, beq, bge, bne, ecall
# Font: CREATOR-V2.pptx · Slide 27: TRADUCCIÓ D'ESTRUCTURES CONDICIONALS
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: addi, beq, bge, bne, ecall
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t27
# ----------------------------------------------------------------------------------------------
.text
main:
# if (t0 == t1) t2 = 1; else t2 = 0;
bne t0, t1, branca_else  # Si NO es compleix, salta
# Bloc THEN:
li  t2, 1
j   fi_if                # OBLIGATORI per no caure a l'else
branca_else:
li  t2, 0
fi_if:
# Avaluació en curtcircuit: si falla 1a o 2a, fora
blez t0, fora_rang       # Si t0 <= 0, ja és fals
li   t1, 10
bge  t0, t1, fora_rang   # Si t0 >= 10, també és fals
# Si arriba aquí, compleix TOTES DUES condicions:
addi t2, t2, 1
fora_rang:
    li a7, 10
    ecall
