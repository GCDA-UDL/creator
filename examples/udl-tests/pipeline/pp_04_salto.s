#
# UdL · Pipeline 04 — Penalizacion de salto tomado (riesgo de control)
# Prediccion "no tomado": si el salto se toma -> Branch-taken stalls
# (1 con el salto resuelto en ID, por defecto; 2 en EX; 3 en MEM).
# Con el salto en ID el comparador necesita t0 en ID y t0 lo escribe la instruccion
# anterior -> 1 burbuja RAW mas (P&H COD 4.8). Resuelto en EX (Ripes) no aparece.
#
.text
main:
    addi t0, x0, 1
    beq  t0, t0, done      # TOMADO (en ID espera 1 ciclo a t0)
    addi t1, x0, 111       # (saltada, entra al pipeline y se descarta)
done:
    addi t2, x0, 1
    li   a7, 10
    ecall
