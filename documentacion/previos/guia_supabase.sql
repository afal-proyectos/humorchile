CREATE TABLE festival (
	id_festival int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre_festival varchar(120) NOT NULL,
	dia_inicio date
);

CREATE TABLE edicion_festival (
	-- Código manual de edición, p. ej. FVM2026 / OLM055
	id_edicion_festival varchar(7) PRIMARY KEY,
	id_festival int NOT NULL, 
	num_edicion_festival int NOT NULL,
	dia_inicio date NOT NULL,
	dia_termino date NOT NULL,
	observacion_e_f varchar(200),
   
	CONSTRAINT fk_id_festival FOREIGN KEY (id_festival) 
		REFERENCES festival(id_festival),
	CONSTRAINT uq_festival_edicion_y_numero UNIQUE (id_festival, num_edicion_festival),
	CONSTRAINT chk_fechas_edicion CHECK(dia_inicio <= dia_termino)
);

CREATE TABLE pais (
    id_pais VARCHAR(5) PRIMARY KEY,
    nombre_pais VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE usuario (
	id_usuario INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    id_pais VARCHAR(5) NOT NULL,
    genero VARCHAR(30) NOT NULL,
    fecha_nacimiento_u DATE NOT NULL,
    fecha_ingreso DATE DEFAULT CURRENT_DATE,
    correo VARCHAR(150) UNIQUE NOT NULL,
    contrasena_hash VARCHAR(255) NOT NULL,
    permisos VARCHAR(20) NOT NULL,
 
    CONSTRAINT fk_id_pais FOREIGN KEY (id_pais) 
		REFERENCES pais(id_pais),
	CONSTRAINT chk_genero CHECK(genero IN('Masculino','Femenino','Ninguno de los anteriores')),
	CONSTRAINT chk_fecha_nacimiento_u CHECK(fecha_nacimiento_u<= CURRENT_DATE),
	CONSTRAINT chk_permisos CHECK(permisos IN('ADMINISTRADOR','MODERADOR','USUARIO'))
);

CREATE TYPE genero_enum AS ENUM ('Masculino', 'Femenino', 'Ninguno de los anteriores');

CREATE TABLE persona(
	id_persona INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre_artistico varchar(50) NOT NULL,
	nombre_real varchar(50) NOT NULL,
	nombre_real2 varchar(50),
	apellido_real varchar(50) NOT NULL,
	apellido_real2 varchar(50),
	genero genero_enum,
	lugar_origen varchar(100),
	fecha_nacimiento_p DATE NOT NULL,
	fecha_muerte_p DATE,

	CONSTRAINT chk_fecha_muerte_p CHECK(fecha_muerte_p IS NULL OR fecha_muerte_p>fecha_nacimiento_p),
	CONSTRAINT chk_fecha_nacimiento_p CHECK(fecha_nacimiento_p <= CURRENT_DATE)
);


CREATE TABLE nacionalidad(
	id_persona int NOT NULL,
	id_pais varchar(5) NOT NULL,
	nacionalidad_orden int,
	
	CONSTRAINT pk_nacionalidad PRIMARY KEY(id_persona,id_pais),
	CONSTRAINT fk_id_persona FOREIGN KEY (id_persona)
		REFERENCES persona(id_persona),
	CONSTRAINT fk_id_pais FOREIGN KEY (id_pais)
		REFERENCES pais(id_pais),
	CONSTRAINT uq_nacionalidad UNIQUE(id_persona, id_pais)
);

CREATE TYPE tipo_elenco_enum AS ENUM ('Individual', 'Pareja', 'Trío','Cuarteto','Gran Elenco');

CREATE TABLE elenco_humor(
	id_elenco_humor INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre_elenco_humor varchar(100) NOT NULL,
	tipo_elenco_humor tipo_elenco_enum NOT NULL
); 

CREATE TABLE integrante_elenco_humor(
	id_elenco_humor int NOT NULL,
	id_persona int NOT NULL,
	fecha_inicio date NOT NULL,
	fecha_fin date,
	
	CONSTRAINT pk_integrante_elenco_humor PRIMARY KEY(id_elenco_humor,id_persona),
	CONSTRAINT fk_id_elenco_humor FOREIGN KEY (id_elenco_humor)
		REFERENCES elenco_humor(id_elenco_humor),
	CONSTRAINT fk_id_persona FOREIGN KEY (id_persona)
		REFERENCES persona(id_persona),
	CONSTRAINT chk_fechas_integrante CHECK(fecha_fin IS NULL OR fecha_inicio < fecha_fin)
);

CREATE TABLE separacion(
	id_separacion INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	id_elenco_humor int NOT NULL,
	num_separacion int NOT NULL,
	inicio_separacion date NOT NULL,
	fin_separacion date,

    CONSTRAINT fk_id_elenco_humor_sep FOREIGN KEY (id_elenco_humor) 
		REFERENCES elenco_humor(id_elenco_humor),
	CONSTRAINT chk_separacion CHECK(fin_separacion IS NULL OR inicio_separacion<fin_separacion),
	CONSTRAINT uq_separacion UNIQUE(id_elenco_humor, num_separacion)
);

CREATE TABLE elenco_animador(
	id_elenco_animador INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	comentario varchar(200)
);

CREATE TABLE integrante_elenco_animador(
	id_elenco_animador INT NOT NULL,
	id_persona INT NOT NULL,

	CONSTRAINT pk_integrante_elenco_animador PRIMARY KEY(id_elenco_animador,id_persona),
	CONSTRAINT fk_id_elenco_animador FOREIGN KEY (id_elenco_animador)
		REFERENCES elenco_animador(id_elenco_animador),
	CONSTRAINT fk_id_persona FOREIGN KEY (id_persona)
		REFERENCES persona(id_persona)
);

CREATE TABLE galardon(
	id_galardon int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	nombre_galardon varchar(100) NOT NULL UNIQUE,
	id_festival int NOT NULL,
	dia_primera_entrega date NOT NULL,
	dia_ultima_entrega date NOT NULL,
	tipo_entrega varchar(20),
	comentario varchar(200),

	CONSTRAINT fk_id_festival_gal FOREIGN KEY (id_festival)
		REFERENCES festival(id_festival),
	CONSTRAINT chk_dia_ultima_entrega CHECK(dia_primera_entrega<=dia_ultima_entrega),
	CONSTRAINT chk_tipo_entrega CHECK(tipo_entrega IN('Publico','Especial'))
);


CREATE TYPE videoregistro_enum AS ENUM ('Completo', 'Parcial', 'Perdido');

CREATE TABLE presentacion(
	id_presentacion int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	id_edicion_festival varchar(7) NOT NULL,
	id_elenco_animador int NOT NULL,
	id_elenco_humor int NOT NULL,
	fecha_presentacion date NOT NULL,
	completada BOOLEAN DEFAULT TRUE,
	duracion interval,
	observacion varchar(200),
	participacion_animador BOOLEAN DEFAULT FALSE,
	videoregistro videoregistro_enum NOT NULL,

	CONSTRAINT fk_id_edicion_festival FOREIGN KEY (id_edicion_festival)
		REFERENCES edicion_festival(id_edicion_festival),
	CONSTRAINT fk_id_elenco_animador FOREIGN KEY (id_elenco_animador)
		REFERENCES elenco_animador(id_elenco_animador),
	CONSTRAINT fk_id_elenco_humor FOREIGN KEY (id_elenco_humor)
		REFERENCES elenco_humor(id_elenco_humor)
);

CREATE TABLE presentacion_galardon(
	id_presentacion int NOT NULL,
	id_galardon int NOT NULL,
	cantidad_galardon int NOT NULL DEFAULT 1,

	CONSTRAINT pk_presentacion_galardon PRIMARY KEY(id_presentacion,id_galardon),
	CONSTRAINT chk_cantidad_galardon CHECK(cantidad_galardon >= 0)
);

CREATE TYPE colaboracion_enum AS ENUM ('Bandejero', 'Humorista Invitado', 'Artista Invitado');

CREATE TABLE colaboracion(
	id_persona int NOT NULL,
	id_presentacion int NOT NULL,
	tipo colaboracion_enum,
	comentario varchar(200),

	CONSTRAINT pk_colaboracion PRIMARY KEY(id_presentacion,id_persona),
	CONSTRAINT fk_id_persona_colab FOREIGN KEY (id_persona)
		REFERENCES persona(id_persona),
	CONSTRAINT fk_id_presentacion_colab FOREIGN KEY (id_presentacion)
		REFERENCES presentacion(id_presentacion)
);

CREATE TABLE calificacion_presentacion(
	id_usuario int NOT NULL,
	id_presentacion int NOT NULL,
	calificacion_pr int NOT NULL,
	comentario varchar(500),
	
	CONSTRAINT pk_calificacion_presentacion PRIMARY KEY(id_presentacion,id_usuario),
	CONSTRAINT fk_id_usuario_cal_p FOREIGN KEY (id_usuario)
		REFERENCES usuario(id_usuario),
	CONSTRAINT fk_id_presentacion_cal_p FOREIGN KEY (id_presentacion)
		REFERENCES presentacion(id_presentacion),
	CONSTRAINT chk_calificacion_pr CHECK (calificacion_pr BETWEEN 1 AND 7)
);

CREATE TABLE calificacion_elenco(
	id_usuario int NOT NULL,
	id_elenco_humor int NOT NULL,
	calificacion_el int NOT NULL,
	comentario varchar(500),
	
	CONSTRAINT pk_calificacion_ele PRIMARY KEY(id_elenco_humor,id_usuario),
	CONSTRAINT fk_id_usuario_cal_e FOREIGN KEY (id_usuario)
		REFERENCES usuario(id_usuario),
	CONSTRAINT fk_id_elenco_cal_e FOREIGN KEY (id_elenco_humor)
		REFERENCES elenco_humor(id_elenco_humor),
	CONSTRAINT chk_calificacion_elenco CHECK (calificacion_el BETWEEN 1 AND 7)
);

CREATE TYPE tipo_sugerencia_enum AS ENUM ('Aporte','Sugerencia', 'Reporte', 'Ayuda','Saludo');
CREATE TYPE estado_sugerencia_enum AS ENUM ('Pendiente','En revisión','Contestada');

CREATE TABLE sugerencia(
	id_sugerencia int GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
	id_usuario int NOT NULL,
	tipo_sugerencia tipo_sugerencia_enum,
	contenido varchar(500) NOT NULL,
	estado_sugerencia estado_sugerencia_enum DEFAULT 'Pendiente',

	CONSTRAINT fk_id_usuario_sug FOREIGN KEY (id_usuario)
		REFERENCES usuario(id_usuario)
);
------Tablas incompletas (aún no necesarias), serán integradas en versiones futuras de la web:

CREATE TABLE recurso_multimedia(
	id_recurso_multimedia

)

CREATE TABLE recurso_multimedia_sistema(
	id_recurso_multimedia_sistema

)
CREATE TABLE frase_amada(
	id_frase_amada

)

CREATE TABLE calificacion_frase_amada(
	id_frase_amada,
	id_usuario,
	calificacion_fr,
	comentario,
)


 