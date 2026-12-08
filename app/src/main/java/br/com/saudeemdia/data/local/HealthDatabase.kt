package br.com.saudeemdia.data.local
import androidx.room.*
import kotlinx.coroutines.flow.Flow
@Entity(tableName="health_providers",indices=[Index("municipalityCode"),Index("normalizedName")]) data class ProviderEntity(@PrimaryKey val id:String,val cnes:String?,val cnpj:String?,val name:String,val normalizedName:String,val kind:String,val uf:String,val municipalityCode:String,val address:String,val phone:String?,val specialties:String="",val operatorCodes:String="",val source:String,val updatedAt:Long)
@Entity(tableName="municipalities") data class MunicipalityEntity(@PrimaryKey val ibgeCode:String,val name:String,val normalizedName:String,val uf:String)
@Entity(tableName="operators") data class OperatorEntity(@PrimaryKey val ansCode:String,val tradeName:String,val legalName:String,val normalizedName:String,val active:Boolean,val updatedAt:Long)
@Entity(tableName="recent_searches") data class RecentSearchEntity(@PrimaryKey(autoGenerate=true) val id:Long=0,val query:String,val uf:String?,val municipality:String?,val specialty:String?,val operator:String?,val createdAt:Long)
@Dao interface HealthDao {
 @Query("SELECT * FROM health_providers WHERE (:uf IS NULL OR uf=:uf) AND (:city IS NULL OR municipalityCode=:city) AND (:name IS NULL OR normalizedName LIKE '%'||:name||'%') AND (:specialty IS NULL OR specialties LIKE '%'||:specialty||'%') AND (:operator IS NULL OR operatorCodes LIKE '%'||:operator||'%') ORDER BY normalizedName LIMIT :limit OFFSET :offset") fun search(uf:String?,city:String?,name:String?,specialty:String?,operator:String?,limit:Int,offset:Int):Flow<List<ProviderEntity>>
 @Query("SELECT * FROM health_providers WHERE cnes=:cnes ORDER BY normalizedName") fun atCnes(cnes:String):Flow<List<ProviderEntity>>
 @Query("SELECT * FROM municipalities WHERE uf=:uf ORDER BY normalizedName") fun municipalities(uf:String):Flow<List<MunicipalityEntity>>
 @Query("SELECT * FROM operators WHERE active=1 ORDER BY normalizedName") fun operators():Flow<List<OperatorEntity>>
 @Insert(onConflict=OnConflictStrategy.REPLACE) suspend fun saveProviders(rows:List<ProviderEntity>)
 @Insert(onConflict=OnConflictStrategy.REPLACE) suspend fun saveMunicipalities(rows:List<MunicipalityEntity>)
 @Insert(onConflict=OnConflictStrategy.REPLACE) suspend fun saveOperators(rows:List<OperatorEntity>)
 @Insert suspend fun saveRecent(row:RecentSearchEntity)
}
@Database(entities=[ProviderEntity::class,MunicipalityEntity::class,OperatorEntity::class,RecentSearchEntity::class],version=1,exportSchema=true) abstract class HealthDatabase:RoomDatabase(){ abstract fun dao():HealthDao }
