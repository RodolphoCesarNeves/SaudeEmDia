package br.com.saudeemdia.data.remote
import com.google.gson.JsonElement
import retrofit2.http.GET
import retrofit2.http.Path
import retrofit2.http.Query
data class IbgeStateDto(val id:Int,val sigla:String,val nome:String)
data class IbgeMunicipalityDto(val id:Int,val nome:String)
interface IbgeApi {
 @GET("api/v1/localidades/estados") suspend fun states(@Query("orderBy") orderBy:String="nome"):List<IbgeStateDto>
 @GET("api/v1/localidades/estados/{uf}/municipios") suspend fun municipalities(@Path("uf") uf:String):List<IbgeMunicipalityDto>
}
interface CnesApi {
 @GET("cnes/estabelecimentos") suspend fun establishments(@Query("codigo_uf") uf:String,@Query("codigo_municipio") municipality:String,@Query("limit") limit:Int=100,@Query("offset") offset:Int=0):JsonElement
 @GET("assistencia-a-saude/cnes-profissionais") suspend fun professionals(@Query("codigo_cnes") cnes:String,@Query("limit") limit:Int=100,@Query("offset") offset:Int=0):JsonElement
}
interface AnsApi { @GET("operadoras-entity/v1/operadoras") suspend fun activeOperators(@Query("status") status:String="ATIVA"):JsonElement }
