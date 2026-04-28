# Projeto de Estudo - Desenvolvimento de Jogo em 8 Horas

Este projeto de estudo é um jogo desenvolvido em um curto período de 8 horas, com o objetivo de aprender e experimentar diferentes conceitos e técnicas de desenvolvimento de jogos em Godot Engine. Abaixo estão as principais descobertas que surgiram das minhas dificuldades:

## Colisões com Inimigos

- Os inimigos que colidem com o jogador e outros inimigos foram implementados usando o nó `CharacterBody2D`.
- Como o nó `CharacterBody2D` não possui sinais para colisões as mesmas foram tratadas de forma apropriada usando o código abaixo:
	```gdscript
	move_and_slide()
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		if collision.get_collider().is_in_group("player"):
			player.hit()
	```
	Isso permite que o jogador seja atingido quando entra em contato com inimigos.

## Reutilização de Scripts

- Os scripts `bullet_spawner` e `player_bullet` foram projetados de forma a serem facilmente reutilizados em outros jogos.
  
## Animações

- Para as animações, deve ser evitado o uso de `AnimatedSprite2D` em conjunto com o `AnimationPlayer`. Nesse projeto descobri que os dois não vão muito bem juntos.
- Para triggar eventos relacionados a animações com mais liberdade testar outras opções ao `AnimatedSprite2D`

## Shader de Hit para o Jogador

- Foi desenvolvido um shader de hit para o jogador que permite controlar a opacidade do shader quando atingido.
- É possivel usando o `AnimationPlayer` criar uma animação usando hit com o shader, isso não foi possivel nesse projeto pois o `AnimationPlayer` não interage bem com o `AnimatedSprite2D`, então a animação foi feita via script.
- O código do shader é o seguinte:
	```gdscript
	shader_type canvas_item;

	uniform float hit_opacity = 0;

	void fragment() {
		COLOR.rgb = texture(TEXTURE, UV).rgb * (1.0 - hit_opacity) + vec3(1,1,1) * hit_opacity;
		COLOR.a = texture(TEXTURE, UV).a;
	}
	```

## Acesso a Nós em Grupos

- Os nós em grupos podem ser acessados da seguinte maneira:
	```gdscript
	@onready var player = get_tree().get_nodes_in_group("player")[0]
	```
- Também é possível verificar se um nó pertence a um grupo específico antes de acessá-lo.

## Colisores de Tiles

Exploramos a abordagem de utilizar um `Area2D` como nó pai de um `TileMap` para criar colisores personalizados em tiles específicos. Essa técnica me permitiu associar eventos a grupos de tiles específicos, o que é valioso para o design de níveis.

Por exemplo:

- Criamos um nó `Area2D` e adicionamos a ele apenas os nós de espinhos como filhos.
- Em seguida, associamos colisores aos tiles no `TileMap`.

Embora a engine exiba um aviso indicando a necessidade de adicionar um colisor ao `Area2D`, a técnica funciona corretamente, uma vez que os colisores associados aos tiles são considerados como se fossem parte do `Area2D`. Agora podemos aproveitar os sinais do `Area2D` para detectar eventos específicos nos nossos tiles.

## Reiniciar o Jogo

- Para reiniciar o jogo de forma simples e rápida, foi implementada a função `die()`, que limpa todos os nós de inimigos e reinicia a cena atual:
	```gdscript
	func die():
		var enemies = get_tree().get_nodes_in_group("enemies")
		for enemy in enemies:
			enemy.queue_free()
		
		get_tree().reload_current_scene()
	```

## Movimentação e Mira

- O script do jogador contém métodos interessantes para movimentação em jogos de plataforma e mirar em diferentes ângulos.

## Uso de RigidBody2D

- Foi observado que o nó `RigidBody2D` é adequado apenas para controlar o jogador em casos muito específicos. Sendo um nó muito centrado em fisica é dificil fazer coisas básicas funcionarem, além disso a interação dele com outros nós é bem complicada.

## Objetos de UI

- Objetos de UI devem estar organizados como filhos de um `CanvasLayer` para garantir um correto posicionamento na tela.

## Uso de Timers

- Timers são ferramentas úteis para gerenciar cooldowns e outros eventos temporizados, e deveriam ter sido usados com mais frequência no desenvolvimento do jogo.

## Camera

- A Camera possui uma propriedade para limitar o quanto ela pode se mover no jogo, isso é especialmente importante em casos onde temos uma borda e não queremos que o jogador veja o que tem além do limite especificado

## Opinião sobre a Godot e o GDScript

Na versão 4 da Godot, atualmente, só é possível compilar com sucesso para a web usando o GDScript. No entanto, parece que esse problema será resolvido nas próximas versões.

O GDScript é uma linguagem relativamente completa, considerando sua idade. No entanto, ainda está longe de ser madura. É uma linguagem orientada a objetos que não incentiva o uso de orientação a objetos de forma eficaz, afetando negativamente sua escalabilidade. A linguagem não possui recursos básicos, como classes abstratas e interfaces, e muitos padrões são implementados de forma improvisada, tornando algumas soluções difíceis de serem implementadas corretamente.

Além disso, o GDScript é considerado lento, mesmo em comparação com o C#, que também não é conhecido por ser rápido. O recurso de auto completar dentro da engine não funciona adequadamente em muitos casos, e a situação piora à medida que o código cresce. As convenções de nomenclatura são inadequadas e, em alguns casos, parece que estão tentando reinventar a roda.

Dado todos esses problemas, pode parecer que investir tanto esforço no desenvolvimento e manutenção de uma linguagem nova, quando a Godot já suporta C#, uma linguagem estabelecida no mercado, não faz sentido. Quando a situação do C# na Godot melhorar, a migração pode se tornar uma opção mais viável. No entanto, parece que o GDScript é a prioridade número um da Godot, e programar em C# na Godot pode parecer um complemento, como se estivesse lá apenas para dar suporte a uma linguagem mais robusta. Isso é relativamente aceitável, considerando que a implementação de C# na Godot é nova e a engine não foi originalmente projetada para funcionar com essa linguagem. Vamos aguardar para ver o que o futuro reserva.

Além disso, é importante notar que muitas das soluções prontas na Godot podem não ser ideais, e muitas vezes é necessário criar soluções personalizadas para ter um maior controle e personalização sobre certas funcionalidades-chave.

Visando nosso objetivo atual, ainda acredito que a Godot é a melhor solução que temos no momento. Testei o MonoGame para comparação, porém a comunidade deles é muito menor e é muito difícil encontrar informações sobre como fazer diversas coisas usando o framework. Além disso, tudo é feito via código, o que não é necessariamente ruim. No entanto, enquanto a Godot ainda possui seus problemas, o desenvolvimento com ela continua relativamente fácil. Não que seja difícil usar o framework, pois ele é bem direto, mas, por ser um framework, é necessário realizar a maior parte do trabalho, isso inclui colisões, fisica, algoritmos de pathfinding, renderização 3D, etc. Pode parecer que não, mas a Godot facilita e agiliza muito o desenvolvimento em comparação com um framework no qual você praticamente precisa programar o jogo do zero.

Agora, parando de surrar a Godot um pouco, é importante ressaltar seus muitos pontos positivos. O fluxo de trabalho com nós na Godot é muito simples, e eu o prefiro mesmo em comparação com engines como a Unity. Além disso, é a melhor engine que já vi até agora em relação ao seu sistema de UI. Ela é extremamente leve e, recentemente, tem recebido muitos incentivos para melhorar. Acredito que o próximo ano será crucial para ver todos esses incentivos sendo aplicados. Isso é bom porque estamos ansiosos por muitos recursos novos. Por outro lado, se, após tanto investimento, a engine não melhorar significativamente até o final de 2024, muitas críticas virão.