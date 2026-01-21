<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class EdukasiSeeder extends Seeder
{
    /**
     * Run the database seeds.
     */
    public function run(): void
    {
        DB::table('edukasis')->insert([
            [
                'dosen_id' => 1,
                'judul' => 'Makanan Sehat dan Jejak Karbon: Hubungan yang Sering Terlupakan',
                'isi' => <<<EOT
Makanan yang kita konsumsi setiap hari tidak hanya berdampak pada kesehatan tubuh, tetapi juga lingkungan. Salah satu cara untuk melihat dampak lingkungan dari makanan adalah melalui konsep jejak karbon. Jejak karbon merujuk pada jumlah emisi gas rumah kaca yang dilepaskan selama siklus hidup produk, dari produksi hingga konsumsi.

Daging sapi, contohnya, memiliki jejak karbon yang sangat tinggi karena memerlukan lahan, air, dan pakan yang banyak. Selain itu, sapi menghasilkan gas metana dari proses pencernaannya, yang jauh lebih berbahaya dari CO₂. Sebaliknya, makanan nabati seperti sayur dan buah memiliki jejak karbon yang jauh lebih rendah.

Kita juga perlu mempertimbangkan sumber dan proses distribusi makanan. Makanan yang diimpor dengan pesawat terbang atau kapal laut menambah emisi karena energi yang digunakan untuk transportasi. Memilih makanan lokal dan musiman bisa membantu menurunkan emisi ini.

Dengan memperhatikan apa yang kita makan, kita tidak hanya menjaga kesehatan tubuh, tetapi juga berkontribusi terhadap keberlanjutan lingkungan. Makanan sehat yang dipilih dengan bijak dapat menjadi bagian dari solusi iklim.

Kesadaran ini harus ditanamkan sejak dini agar masyarakat dapat membuat pilihan makan yang cerdas, bukan hanya dari segi gizi, tetapi juga dampak ekologisnya. Pilihan individu, jika dilakukan secara kolektif, akan membawa dampak besar bagi bumi.

Kita juga harus menyadari bahwa makanan olahan dan instan sering kali menggunakan energi tinggi dalam proses produksinya. Tak hanya itu, kemasan plastik dan limbahnya menambah permasalahan lingkungan baru yang sulit terurai.

Edukasi seputar makanan sehat perlu diperluas, mencakup topik-topik seperti produksi makanan, distribusi, limbah, dan keberlanjutan. Dengan begitu, masyarakat dapat melihat makanan sebagai bagian dari sistem ekologi, bukan sekadar kebutuhan biologis.

Mengurangi konsumsi makanan hewani, memperbanyak konsumsi sayuran dan buah lokal, serta menghindari pemborosan makanan adalah langkah kecil yang bisa kita ambil.

Ingatlah bahwa makanan adalah pilihan harian yang bisa menjadi bentuk kepedulian terhadap bumi. Mulailah dari diri sendiri, dari meja makan sendiri.

Makanan sehat bukan hanya tentang tubuh yang kuat, tapi juga planet yang tetap lestari untuk generasi mendatang.
EOT,
                'foto' => null,
                'foto_mime_type' => null,
                'foto_name' => null,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'dosen_id' => 1,
                'judul' => 'Pola Makan Berkelanjutan untuk Masa Depan Bumi',
                'isi' => <<<EOT
Pola makan berkelanjutan adalah pola makan yang mempertimbangkan tiga aspek penting: kesehatan individu, kelestarian lingkungan, dan keadilan sosial. Saat ini, perubahan iklim menjadi tantangan besar yang dihadapi dunia, dan pola makan menjadi salah satu penyumbang utama emisi gas rumah kaca.

Menurut FAO, sektor pertanian, termasuk peternakan, bertanggung jawab atas sekitar 25% dari total emisi gas rumah kaca global. Produksi daging merah, khususnya, sangat boros energi dan air. Oleh karena itu, mengurangi konsumsi daging dan beralih ke protein nabati bisa menjadi langkah signifikan dalam menurunkan emisi karbon.

Pola makan berbasis tumbuhan (plant-based diet) terbukti dapat menurunkan risiko penyakit seperti diabetes, hipertensi, dan jantung. Selain itu, pola ini menggunakan lebih sedikit sumber daya alam dibandingkan pola makan tinggi daging.

Kita juga harus mendukung pertanian lokal dan organik. Selain lebih segar dan bernutrisi, makanan lokal tidak memerlukan transportasi jarak jauh yang menghasilkan emisi karbon tinggi. Pertanian organik juga menghindari penggunaan pestisida kimia yang dapat mencemari tanah dan air.

Mengurangi limbah makanan juga merupakan bagian dari pola makan berkelanjutan. Sekitar sepertiga makanan di dunia terbuang setiap tahunnya. Limbah ini tidak hanya menyia-nyiakan makanan, tapi juga energi dan air yang digunakan untuk memproduksinya.

Pendidikan tentang pola makan berkelanjutan harus dimulai sejak dini. Anak-anak harus diajarkan bahwa makanan yang mereka pilih tidak hanya mempengaruhi tubuh mereka, tetapi juga planet tempat mereka tinggal.

Inovasi dalam industri makanan juga penting. Munculnya daging nabati (plant-based meat), pertanian vertikal, dan sistem distribusi pangan yang efisien dapat membantu menciptakan sistem pangan yang lebih ramah lingkungan.

Masyarakat perlu diberi akses informasi dan pilihan yang jelas agar bisa membuat keputusan makan yang berkelanjutan. Harga yang terjangkau dan ketersediaan produk sehat menjadi kunci kesuksesan pola makan berkelanjutan.

Setiap individu punya peran. Tidak perlu perubahan ekstrem, cukup dimulai dari mengurangi konsumsi daging, memperbanyak sayuran, dan membeli dari petani lokal.

Dengan memilih pola makan yang berkelanjutan, kita menjaga kesehatan tubuh sekaligus kesehatan bumi. Ini adalah investasi untuk masa depan generasi mendatang.
EOT,
                'foto' => null,
                'foto_mime_type' => null,
                'foto_name' => null,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            // Tambahkan 3 edukasi lainnya secara mirip
            [
                'dosen_id' => 1,
                'judul' => 'Mengapa Kita Harus Mengurangi Konsumsi Daging Merah?',
                'isi' => <<<EOT
Konsumsi daging merah secara berlebihan bukan hanya berdampak buruk bagi kesehatan, tapi juga lingkungan. Daging sapi, kambing, dan babi termasuk jenis daging dengan jejak karbon tertinggi dibandingkan dengan sumber protein lainnya.

Proses peternakan menghasilkan emisi metana, gas rumah kaca yang lebih kuat dari karbon dioksida. Selain itu, peternakan membutuhkan lahan yang luas, yang sering kali diperoleh dengan cara deforestasi.

Konsumsi daging merah yang tinggi juga dikaitkan dengan peningkatan risiko kanker usus besar dan penyakit jantung. Menggantinya dengan protein nabati seperti tahu, tempe, dan kacang-kacangan dapat menjadi pilihan yang lebih sehat dan ramah lingkungan.

Mengurangi konsumsi daging bukan berarti menjadi vegetarian penuh. Prinsip *Meatless Monday* atau sehari tanpa daging bisa menjadi awal perubahan yang positif.

Restoran dan kantin sekolah dapat mendukung dengan menyediakan lebih banyak menu berbasis tumbuhan. Edukasi kepada konsumen juga penting agar masyarakat memahami alasan di balik perubahan ini.

Setiap piring yang kita isi mencerminkan nilai dan pilihan kita. Mengurangi daging artinya memberi ruang bagi keanekaragaman hayati dan penghematan sumber daya.

Kita perlu membuat sistem pangan yang tidak hanya berfokus pada produksi besar-besaran, tetapi juga keseimbangan antara kebutuhan manusia dan keberlanjutan bumi.

Pemerintah dapat memberikan insentif bagi pertanian tanaman pangan lokal agar masyarakat memiliki alternatif protein yang mudah dijangkau.

Masa depan makanan tidak harus bergantung pada peternakan besar. Pertanian berkelanjutan bisa menjadi solusinya.

Kesehatan, keberlanjutan, dan etika – semua bisa kita pertimbangkan hanya dari satu keputusan sederhana: apa yang kita makan hari ini.
EOT,
                'foto' => null,
                'foto_mime_type' => null,
                'foto_name' => null,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'dosen_id' => 1,
                'judul' => 'Makanan Lokal dan Musiman: Pilihan Cerdas untuk Bumi',
                'isi' => <<<EOT
Makanan lokal dan musiman memiliki banyak manfaat, tidak hanya untuk kesehatan tubuh, tetapi juga untuk lingkungan. Produk lokal berarti diproduksi lebih dekat dengan tempat tinggal kita, sehingga tidak membutuhkan transportasi panjang yang menghasilkan banyak emisi karbon.

Selain itu, makanan musiman biasanya lebih segar, bergizi, dan tidak memerlukan bahan kimia tambahan untuk memperpanjang masa simpan. Ini juga mengurangi kebutuhan akan pendinginan dan pengemasan berlebihan.

Mendukung petani lokal juga berarti memperkuat ekonomi lokal dan menjaga ketahanan pangan. Kita membantu menciptakan sistem pangan yang lebih mandiri dan berkeadilan.

Sayangnya, gaya hidup modern membuat kita terbiasa dengan makanan instan dan produk impor yang sebenarnya bisa digantikan oleh bahan lokal.

Edukasi kepada masyarakat tentang pentingnya makanan lokal dan musiman perlu ditingkatkan. Banyak yang belum tahu bahwa pilihan ini bisa berdampak besar pada penurunan jejak karbon nasional.

Program seperti pasar tani, koperasi pangan, dan pertanian komunitas bisa menjadi jembatan antara konsumen dan petani lokal.

Kebijakan pemerintah juga perlu mendukung distribusi makanan lokal agar tidak kalah saing dengan produk impor.

Masyarakat dapat memulai dari hal sederhana: membeli sayur dari pasar tradisional, menanam sendiri di pekarangan, atau berlangganan dari petani lokal.

Memasak dengan bahan lokal juga membuka peluang eksplorasi rasa dan kekayaan kuliner daerah.

Dengan kembali ke makanan lokal dan musiman, kita tidak hanya makan lebih sehat tetapi juga menjaga warisan budaya dan bumi kita.
EOT,
                'foto' => null,
                'foto_mime_type' => null,
                'foto_name' => null,
                'created_at' => now(),
                'updated_at' => now(),
            ],
            [
                'dosen_id' => 1,
                'judul' => 'Mengelola Limbah Makanan untuk Dunia yang Lebih Bersih',
                'isi' => <<<EOT
Limbah makanan adalah masalah besar yang sering diabaikan. Sekitar sepertiga makanan yang diproduksi di dunia terbuang sia-sia setiap tahunnya. Ini bukan hanya pemborosan bahan makanan, tapi juga energi, air, dan lahan yang digunakan untuk memproduksinya.

Ketika makanan dibuang ke tempat pembuangan akhir, ia membusuk dan menghasilkan metana – gas rumah kaca yang sangat kuat. Ini memperparah pemanasan global dan merusak kualitas udara.

Kita bisa mengurangi limbah makanan dengan perencanaan makan yang lebih baik, membeli secukupnya, dan menyimpan makanan dengan benar. Menggunakan kembali sisa makanan untuk makanan baru juga sangat dianjurkan.

Kompos adalah solusi alami yang bisa mengubah sisa makanan menjadi pupuk organik, bukan polusi. Banyak rumah tangga dan komunitas sudah memulai langkah ini.

Restoran, hotel, dan supermarket harus memiliki sistem pengelolaan limbah makanan yang efisien dan bertanggung jawab.

Pendidikan dan kampanye publik perlu menanamkan nilai-nilai anti pemborosan sejak usia dini. Anak-anak bisa dilatih untuk menghargai makanan dan tidak membuang-buangnya.

Aplikasi teknologi bisa membantu, seperti platform donasi makanan berlebih untuk mereka yang membutuhkan.

Mengelola limbah makanan bukan hanya tugas individu, tapi juga sistem. Pemerintah harus punya regulasi dan insentif untuk mengurangi pemborosan makanan secara nasional.

Menghargai makanan berarti menghargai seluruh proses di baliknya – dari petani, alam, hingga sumber daya yang terlibat.

Dengan mengelola limbah makanan, kita menciptakan dunia yang lebih efisien, adil, dan bersih.
EOT,
                'foto' => null,
                'foto_mime_type' => null,
                'foto_name' => null,
                'created_at' => now(),
                'updated_at' => now(),
            ],
        ]);
    }
}
