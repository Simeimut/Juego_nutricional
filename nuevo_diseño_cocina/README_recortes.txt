PAQUETE DE RECURSOS DE AVENTURA NUTRICIONAL

Se conserva todo el contenido original del ZIP y se agregan recortes individuales.

1) characters/personajes_comiendo_individuales/
   - nina_comiendo_01.png a nina_comiendo_04.png
   - nino_comiendo_01.png a nino_comiendo_04.png
   Cada PNG contiene un solo personaje, con transparencia y margen de seguridad.
   Los cuatro recortes de cada personaje corresponden a las cuatro poses que estaban
   en personajes_comiendo.png. No se han inventado fotogramas ni se ha alterado el arte.

2) props/tabla_cortar_cenital_individual.png
   Recorte individual de la tabla de cortar tomada de materiales_cocina_cenital.png.

Los originales se conservan:
- characters/personajes_comiendo.png
- props/materiales_cocina_cenital.png

Sugerencia Godot:
- Cargar únicamente los PNG individuales del personaje seleccionado.
- Mostrar un solo Sprite2D/TextureRect del personaje a la vez.
- Para la secuencia de comer, usar las cuatro poses como estados/animación si el orden visual
  coincide con el movimiento deseado; no asumir que son fotogramas temporizados sin probarlos.
- Colocar la tabla_cortar_cenital_individual.png debajo del ingrediente en la estación de corte.
