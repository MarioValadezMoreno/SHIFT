# conversacion

## Propósito

Las preguntas que el profesor puede hacer al alumno en cada visita. Es ambientación: lo que se pregunta da contexto y pistas, pero no cambia el veredicto. Preguntar sí tiene efectos: da +1 en encuestas al sellar y puede cambiar el ánimo del alumno.

## Forma del árbol

`dialogue.tree` en el JSON del caso: una lista de nodos `{"q": etiqueta del botón, "a": respuesta del alumno, "next": [nodos hijos]}`.

```
tree
├── q1 → a1
│   ├── q1.1 → a1.1
│   └── q1.2 → a1.2
└── q2 → a2
    ├── q2.1 → a2.1
    └── q2.2 → a2.2
```

Todos los casos actuales tienen 2 niveles y 2 preguntas por nivel: el jugador hace como mucho 2 preguntas por alumno.

## Interacciones

- **despacho** crea un `ConversationTree` nuevo en cada visita, pide `options()` para rotular los dos botones y llama a `choose(i)` al pulsar uno.
- **casos** define el árbol. Las etiquetas empiezan por "Sobre…" y tienen que caber en una línea del botón.

## Código

`systems/conversation_tree.gd` (`class_name ConversationTree`).
