# Trabalho Final de Projetos - Merge Sort em MIPS Assembly
# Integrantes - Myllena Roberto Farias (GRR 2026****), Celiane Machado (GRR 20260578), Ana Beatriz Cavalcante (GRR 2026****)

.data
    vetor:
        .align 2
        .space 20 #4 elementos + 1 espaço por segurança

.text
.globl main
    # ----------------------------------------------------------------
    #                          1. (main)
    # ----------------------------------------------------------------
    main:
        la $a0, vetor             # $a0 = endereço base do vetor
        li $a1, 0                 # $a1 = esq = 0

        li $t0, 0                 # t0 indica o índice atual do vetor (bytes)
        li $t2, 4                 # t2 vai ser usado pra preencher o vetor de 4 a 1
        
        li $t1, 4                 # t1 eh o tamanho do vetor (bytes)
        addi $a2, $t1, -1         # dir = tam - 1

        li $t3, 16                # t3 = limite em bytes para preencher
        jal preenche_vetor
        jal merge_sort

        # Encerrar o programa
        li $v0, 10                # código 10 encerra a execução
        syscall                   # chama o sistema para finalizar
    
    # ---------------------- Preenche o vetor ------------------------
    # { 4, 3, 2, 1}
    preenche_vetor:
        beq $t0, $t3, vetor_cheio    #quando indice = TAM, terminou de preencher
        sw $t2, vetor($t0)           #vetor no indice t0 recebe t2 atual 
        addi $t0, $t0, 4             #indice vai pro proximo elemento
        addi $t2, $t2, -1            #valor diminui uma unidade
        j preenche_vetor
    vetor_cheio: 
        jr $ra
    # ----------------------------------------------------------------

    # ----------------------------------------------------------------
    #                        2. (merge_sort)                           
    # ----------------------------------------------------------------
    merge_sort:
        # Salva $ra, $a0, $a1, $a2 e $s0 na pilha
        addi $sp, $sp, -20
        sw $ra, 16($sp)   
        sw $a0, 12($sp)       
        sw $a1, 8($sp)
        sw $a2, 4($sp)
        sw $s0, 0($sp)

        slt $t3, $a1, $a2                 # Se a1 < a2, t3 = 1, senão, t3 = 0;
        beq $t3, $zero, fim_merge_sort    # se a1 >= a2, pula para o fim

        #calcular o meio (s0) -> (esq + dir) / 2
        add $s0, $a1, $a2
        srl $s0, $s0, 1

        # Recursão 1
        # parametros : vetor ($a0), esq($a1), "nova direita" (meio $s0)
        move $a2, $s0
        jal merge_sort

        # Recursão 2
        # parametros : vetor, meio, direita
        addi $a1, $s0, 1    #(esq = meio + 1)
        lw $a2, 4($sp)
        jal merge_sort

        # parametros : v, esq, meio, direita
        lw $a1, 8($sp)
        lw $a2, 4($sp)
        jal merge


    fim_merge_sort: 
        # Restaura a pilha
        lw $s0, 0($sp)
        lw $a2, 4($sp)
        lw $a1, 8($sp)
        lw $a0, 12($sp) 
        lw $ra, 16($sp)         
        addi $sp, $sp, 20
        jr $ra
    
    # ----------------------------------------------------------------
    #                          3. (merge)
    # ----------------------------------------------------------------
    
    # junção ordenada das duas metades ordenadas, usando troca simples (bubble) local
    merge:
        move $t3, $a2 # t3 = direita (limite)

    for_externo: 
        # Se esq < t3, entra no for e limite(t3)--
        slt $t4, $a1, $t3
        beq $t4, $zero, fim_merge
        move $t4, $a1

    for_interno:
        #for t4(j) = esq, t4(j) < limite(t3), t4++
        slt $t5, $t4, $t3       # Se t4(j) < limite, 0
        beq $t5, $zero, fim_for_interno

        sll $t5, $t4, 2         # calcula t4(j) * 4 (índice para bytes)
        add $t5, $a0, $t5       # calcula o endereço de vetor[j]

        lw $t6, 0($t5)          # t6 = vetor[j]
        lw $t7, 4($t5)          # t7 = vetor[j + 1]

        slt $t8, $t7, $t6       # se vetor[j + 1] < vetor[j] -> t8 = 1, senão, t8 = 0
        beq $t8, $zero, nao_troca

        sw $t7, 0($t5)          # escreve o valor de v[j+1] em v[j]
        sw $t6, 4($t5)          # escreve o valor de v[j] em v[j+1]

    nao_troca:
        addi $t4, $t4, 1        # j++
        j for_interno           # vai para a proxima iteracao

    fim_for_interno:
        addi $t3, $t3, -1       # Sai do for interno e limite do for externo diminui em 1
        j for_externo

    fim_merge:
        jr $ra
