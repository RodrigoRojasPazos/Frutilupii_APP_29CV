//En el datasources definimos  como queremos que se nuestros

//Clase abstracta porque no quiero crear instancias de ella
//Definimos como luce el origen de los datos que vamos a obtener
//Definir metodos para obtener la data

//Origen de datos
import '../entities/movie.dart';

abstract class MovieDatasources 
{
//Para definir la pagina en donde vamos a comenzar a consumir
Future<List<Movie>> getNowPlaying ({int page = 1});
}

//https://www.themoviedb.org
//https://deveeloper.themoviedb.org/docs/getting-started 