// === Esquema para ver el diagrama en un editor visual -> dbdiagram.io ===//
//No es funcional, solo de caracter informativo.

// === ENUMS (Tipos personalizados de PostgreSQL) ===

Enum genero_enum {
  "Masculino"
  "Femenino"
  "Ninguno de los anteriores"
}

Enum tipo_elenco_enum {
  "Individual"
  "Pareja"
  "Trío"
  "Cuarteto"
  "Gran Elenco"
}

Enum videoregistro_enum {
  "Completo"
  "Parcial"
  "Perdido"
}

Enum colaboracion_enum {
  "Bandejero"
  "Humorista Invitado"
  "Artista Invitado"
}

Enum tipo_sugerencia_enum {
  "Aporte"
  "Sugerencia"
  "Reporte"
  "Ayuda"
  "Saludo"
}

Enum estado_sugerencia_enum {
  "Pendiente"
  "En revisión"
  "Contestada"
}

// === TABLAS ===

Table festival {
  id_festival int [pk, increment, note: "GENERATED ALWAYS AS IDENTITY"]
  nombre_festival varchar(120) [not null]
  dia_inicio date
}

Table edicion_festival {
  id_edicion_festival varchar(7) [pk, note: "Código manual p. ej. FVM2026 / OLM055"]
  id_festival int [not null]
  num_edicion_festival int [not null]
  dia_inicio date [not null, note: "CHECK (dia_inicio <= dia_termino)"]
  dia_termino date [not null]
  observacion_e_f varchar(200)

  indexes {
    (id_festival, num_edicion_festival) [unique, name: "uq_festival_edicion_y_numero"]
  }
}

Table pais {
  id_pais varchar(5) [pk]
  nombre_pais varchar(100) [unique, not null]
}

Table usuario {
  id_usuario int [pk, increment, note: "GENERATED ALWAYS AS IDENTITY"]
  nombre varchar(50) [not null]
  id_pais varchar(5) [not null]
  genero varchar(30) [not null, note: "CHECK (Masculino/Femenino/Ninguno)"]
  fecha_nacimiento_u date [not null, note: "CHECK (<= CURRENT_DATE)"]
  fecha_ingreso date [default: `CURRENT_DATE`]
  correo varchar(150) [unique, not null]
  contrasena_hash varchar(255) [not null]
  permisos varchar(20) [not null, note: "CHECK (ADMINISTRADOR/MODERADOR/USUARIO)"]
}

Table persona {
  id_persona int [pk, increment, note: "GENERATED ALWAYS AS IDENTITY"]
  nombre_artistico varchar(50) [not null]
  nombre_real varchar(50) [not null]
  nombre_real2 varchar(50)
  apellido_real varchar(50) [not null]
  apellido_real2 varchar(50)
  genero genero_enum
  lugar_origen varchar(100)
  fecha_nacimiento_p date [not null, note: "CHECK (<= CURRENT_DATE)"]
  fecha_muerte_p date [note: "CHECK (NULL OR > fecha_nacimiento_p)"]
}

Table nacionalidad {
  id_persona int [not null]
  id_pais varchar(5) [not null]
  nacionalidad_orden int

  indexes {
    (id_persona, id_pais) [pk]
    (id_persona, id_pais) [unique, name: "uq_nacionalidad"]
  }
}

Table elenco_humor {
  id_elenco_humor int [pk, increment, note: "GENERATED ALWAYS AS IDENTITY"]
  nombre_elenco_humor varchar(100) [not null]
  tipo_elenco_humor tipo_elenco_enum [not null]
}

Table integrante_elenco_humor {
  id_elenco_humor int [not null]
  id_persona int [not null]
  fecha_inicio date [not null]
  fecha_fin date [note: "CHECK (NULL OR > fecha_inicio)"]

  indexes {
    (id_elenco_humor, id_persona) [pk]
  }
}

Table separacion {
  id_separacion int [pk, increment, note: "GENERATED ALWAYS AS IDENTITY"]
  id_elenco_humor int [not null]
  num_separacion int [not null]
  inicio_separacion date [not null]
  fin_separacion date [note: "CHECK (NULL OR > inicio_separacion)"]

  indexes {
    (id_elenco_humor, num_separacion) [unique, name: "uq_separacion"]
  }
}

Table elenco_animador {
  id_elenco_animador int [pk, increment, note: "GENERATED ALWAYS AS IDENTITY"]
  comentario varchar(200)
}

Table integrante_elenco_animador {
  id_elenco_animador int [not null]
  id_persona int [not null]

  indexes {
    (id_elenco_animador, id_persona) [pk]
  }
}

Table galardon {
  id_galardon int [pk, increment, note: "GENERATED ALWAYS AS IDENTITY"]
  nombre_galardon varchar(100) [unique, not null]
  id_festival int [not null]
  dia_primera_entrega date [not null]
  dia_ultima_entrega date [not null, note: "CHECK (>= dia_primera_entrega)"]
  tipo_entrega varchar(20) [note: "CHECK (Publico/Especial)"]
  comentario varchar(200)
}

Table presentacion {
  id_presentacion int [pk, increment, note: "GENERATED ALWAYS AS IDENTITY"]
  id_edicion_festival varchar(7) [not null]
  id_elenco_animador int [not null]
  id_elenco_humor int [not null]
  fecha_presentacion date [not null]
  completada boolean [default: true]
  duracion interval
  observacion varchar(200)
  participacion_animador boolean [default: false]
  videoregistro videoregistro_enum [not null]
}

Table presentacion_galardon {
  id_presentacion int [not null]
  id_galardon int [not null]
  cantidad_galardon int [not null, default: 1, note: "CHECK (>= 0)"]

  indexes {
    (id_presentacion, id_galardon) [pk]
  }
}

Table colaboracion {
  id_persona int [not null]
  id_presentacion int [not null]
  tipo colaboracion_enum
  comentario varchar(200)

  indexes {
    (id_presentacion, id_persona) [pk]
  }
}

Table calificacion_presentacion {
  id_usuario int [not null]
  id_presentacion int [not null]
  calificacion_pr int [not null, note: "CHECK (BETWEEN 1 AND 7)"]
  comentario varchar(500)

  indexes {
    (id_presentacion, id_usuario) [pk]
  }
}

Table calificacion_elenco {
  id_usuario int [not null]
  id_elenco_humor int [not null]
  calificacion_el int [not null, note: "CHECK (BETWEEN 1 AND 7)"]
  comentario varchar(500)

  indexes {
    (id_elenco_humor, id_usuario) [pk]
  }
}

Table sugerencia {
  id_sugerencia int [pk, increment, note: "GENERATED ALWAYS AS IDENTITY"]
  id_usuario int [not null]
  tipo_sugerencia tipo_sugerencia_enum
  contenido varchar(500) [not null]
  estado_sugerencia estado_sugerencia_enum [default: 'Pendiente']
}

// === RELACIONES / CLAVES FORÁNEAS ===

Ref: edicion_festival.id_festival > festival.id_festival [delete: cascade]

Ref: usuario.id_pais > pais.id_pais

Ref: nacionalidad.id_persona > persona.id_persona
Ref: nacionalidad.id_pais > pais.id_pais

Ref: integrante_elenco_humor.id_elenco_humor > elenco_humor.id_elenco_humor
Ref: integrante_elenco_humor.id_persona > persona.id_persona

Ref: separacion.id_elenco_humor > elenco_humor.id_elenco_humor

Ref: integrante_elenco_animador.id_elenco_animador > elenco_animador.id_elenco_animador
Ref: integrante_elenco_animador.id_persona > persona.id_persona

Ref: galardon.id_festival > festival.id_festival

Ref: presentacion.id_edicion_festival > edicion_festival.id_edicion_festival
Ref: presentacion.id_elenco_animador > elenco_animador.id_elenco_animador
Ref: presentacion.id_elenco_humor > elenco_humor.id_elenco_humor

Ref: presentacion_galardon.id_presentacion > presentacion.id_presentacion
Ref: presentacion_galardon.id_galardon > galardon.id_galardon

Ref: colaboracion.id_persona > persona.id_persona
Ref: colaboracion.id_presentacion > presentacion.id_presentacion

Ref: calificacion_presentacion.id_usuario > usuario.id_usuario
Ref: calificacion_presentacion.id_presentacion > presentacion.id_presentacion

Ref: calificacion_elenco.id_elenco_humor > elenco_humor.id_elenco_humor
Ref: calificacion_elenco.id_usuario > usuario.id_usuario


Ref: sugerencia.id_usuario > usuario.id_usuario

// === FIN ===