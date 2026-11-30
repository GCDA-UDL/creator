# ----------------------------------------------------------------------------------------------
# Diapositiva 35 — Tipus de subrutines: fulla i no fulla (context: a0 = 7, a1 = 12 → imprimeix 24)
# Font: CREATOR-V2.pptx · Slide 35: TIPUS DE SUBRUTINES
# Autors: Rosana Tomàs, Alberto Tena, Vitor da Silva — EC2, Universitat de Lleida, 2026
# Mnemònics: bge, jalr
# Nota: fragment del material envoltat amb .text / main / sortida (ecall 10) per poder-lo executar; les línies «context UdL» no són del material.
# CREATOR: Examples › «udl-ec2-teoria» · enllaç ?architecture=RISC-V (RV32IMFD)&example_set=udl-ec2-teoria&example=t35
# ----------------------------------------------------------------------------------------------
.text
main:
    li a0, 7            # context UdL: arguments
    li a1, 12
    jal ra, calcula_doble_max
    li a7, 1            # imprimeix 2 · max = 24
    ecall
    li a7, 10
    ecall

#Calcula el màxim entre a0 i a1 usant només registres
 max:
   bge a0, a1, bigger   # Si a0 >= a1, ja està a a0
   mv a0, a1            # Si no, el màxim és a1
 bigger:
   jr ra                # No cal tocar la pila (sp)
# Crida una altra funció -> OBLIGATORI desar ra
 calcula_doble_max:
   addi sp, sp, -4 #1. Reserva 4 bytes a la pila
   sw ra, 0(sp)    #2. Desa l'adreça de retorn al main
   jal ra, max     #3. Aquest jal sobreescriu ra
   slli a0, a0, 1  #   Multiplica el màxim per 2
   lw ra, 0(sp)    #4. Recupera el ra original
   addi sp, sp, 4  #5. Allibera la pila
   jr ra           #6. Torna al main sense perdre's
