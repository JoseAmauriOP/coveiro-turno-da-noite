// Névoa que anda devagar sobre a arena, com as bordas da tela escurecidas.
shader_type canvas_item;  // shader 2D

// "uniform" = valor que dá para ajustar no Inspetor, sem mexer no código.
uniform vec4 cor_nevoa : source_color = vec4(0.55, 0.6, 0.75, 1.0);
uniform float densidade : hint_range(0.0, 1.0) = 0.42;   // o quanto a névoa aparece
uniform float velocidade = 0.06;                         // o quanto ela anda
uniform float vinheta : hint_range(0.0, 2.0) = 0.9;      // força das bordas escuras

// Número "sorteado" a partir de uma posição: a mesma posição dá sempre o mesmo número.
float sorteio(vec2 p) {
	// Sem sin(): no navegador ele perde precisão e a névoa fica "quadriculada".
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

// Ruído de valor: sorteia os 4 cantos de um quadrado e mistura suavemente entre eles.
float ruido(vec2 p) {
	vec2 celula = floor(p);   // em qual quadrado estou
	vec2 dentro = fract(p);   // onde estou dentro dele (de 0 a 1)
	vec2 suave = dentro * dentro * (3.0 - 2.0 * dentro);

	float cima = mix(sorteio(celula), sorteio(celula + vec2(1.0, 0.0)), suave.x);
	float baixo = mix(sorteio(celula + vec2(0.0, 1.0)), sorteio(celula + vec2(1.0, 1.0)), suave.x);
	return mix(cima, baixo, suave.y);
}

// Roda uma vez para cada ponto da tela.
void fragment() {
	// UV vai de (0,0) a (1,1). TIME é o tempo em segundos.
	vec2 pos = UV * vec2(1.78, 1.0);  // corrige a proporção 16:9

	// Duas camadas de ruído, com tamanhos e velocidades diferentes.
	float camada1 = ruido((pos + vec2(TIME * velocidade, 0.0)) * 4.0);
	float camada2 = ruido((pos - vec2(TIME * velocidade * 1.7, TIME * velocidade * 0.5)) * 9.0);
	float nevoa = camada1 * 0.65 + camada2 * 0.35;
	// Aumenta o contraste: separa manchas de névoa e áreas limpas.
	nevoa = smoothstep(0.35, 0.75, nevoa);

	// Vinheta: quanto mais longe do centro, mais escuro.
	float borda = smoothstep(0.35, 0.8, distance(UV, vec2(0.5)));

	// COLOR é a cor final deste ponto: o último valor (alfa) é a transparência.
	COLOR.rgb = mix(cor_nevoa.rgb, vec3(0.0), borda);
	COLOR.a = clamp(nevoa * densidade + borda * vinheta * 0.6, 0.0, 1.0);
}
