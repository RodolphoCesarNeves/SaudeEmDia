package br.com.saudeemdia.di
import android.content.Context
import androidx.room.Room
import br.com.saudeemdia.data.local.HealthDatabase
import br.com.saudeemdia.data.remote.*
import dagger.Module
import dagger.Provides
import dagger.hilt.InstallIn
import dagger.hilt.android.qualifiers.ApplicationContext
import dagger.hilt.components.SingletonComponent
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import java.util.concurrent.TimeUnit
import javax.inject.Singleton
@Module @InstallIn(SingletonComponent::class) object NetworkModule {
 @Provides @Singleton fun client():OkHttpClient { val log=HttpLoggingInterceptor().apply{level=HttpLoggingInterceptor.Level.BASIC};return OkHttpClient.Builder().addInterceptor(log).connectTimeout(20,TimeUnit.SECONDS).readTimeout(30,TimeUnit.SECONDS).build() }
 private fun retrofit(url:String,c:OkHttpClient)=Retrofit.Builder().baseUrl(url).client(c).addConverterFactory(GsonConverterFactory.create()).build()
 @Provides @Singleton fun ibge(c:OkHttpClient):IbgeApi=retrofit("https://servicodados.ibge.gov.br/",c).create(IbgeApi::class.java)
 @Provides @Singleton fun cnes(c:OkHttpClient):CnesApi=retrofit("https://apidadosabertos.saude.gov.br/",c).create(CnesApi::class.java)
 @Provides @Singleton fun ans(c:OkHttpClient):AnsApi=retrofit("https://www.ans.gov.br/",c).create(AnsApi::class.java)
 @Provides @Singleton fun db(@ApplicationContext c:Context):HealthDatabase=Room.databaseBuilder(c,HealthDatabase::class.java,"saude-em-dia.db").build()
 @Provides fun dao(db:HealthDatabase)=db.dao()
}
