/*
	Cara mengganti nama column 
*/
-- alter table coffee_product.dataset_sql
-- rename column ï»¿Nama_Produk to Nama_Produk;

/*
	MENAMBAHKAN / ADD columns id  
	Menambahkan kolom id baru ke tabel dan menjadikannya sebagai Primary Key dengan properti Auto Increment.
*/
-- Langkah 1: Tambahkan kolom ID
-- ALTER TABLE dataset_sql
-- ADD COLUMN id INT NOT NULL FIRST;

-- -- Langkah 2: Jadikan ID sebagai Primary Key dan Auto Increment
-- ALTER TABLE dataset_sql
-- MODIFY COLUMN id INT NOT NULL AUTO_INCREMENT,
-- ADD PRIMARY KEY (id);

-- -- Menampilkan 10 baris table menggunakan fungsi limit 
-- select * from
-- dataset_sql
-- limit 10;

/*
	CLEANING DATA
*/

-- Menghapus Nama_produk yang memiliki kata kunci = ["Mobil","Car","Parfume","Mesin","Penggiling"]
-- DELETE FROM dataset_sql
-- WHERE (
--     Nama_Produk LIKE '%Mobil%' -- Function Like digunakan untuk mencari Kata Kunci pada Tabel Nama_Produk
--     OR Nama_Produk LIKE '%Car%'
--     OR Nama_Produk LIKE '%Parfume%'
--     OR Nama_Produk LIKE '%Mesin%'
--     OR Nama_Produk LIKE '%Penggiling%'
-- ) 
-- AND id IN (122, 281); # id merupakan primary key

-- DELETE FROM dataset_sql
-- WHERE Nama_Produk RLIKE 'Mobil|Car|Parfume|Mesin|Penggiling';

-- select * FROM dataset_sql
-- WHERE Nama_Produk LIKE '%Mobil%' OR '%Car%' OR '%Parfume%' OR '%Mesin%' OR '%Penggiling%';

/*
	Menampilkan Daftar Penjualan Produk Coffee Tertinggi di Tokopedia
*/
select Nama_Produk, Terjual 
FROM dataset_sql
where Terjual > 1000 -- Memfilter produk dengan akumulasi penjualan lebih dari 1000 unit
order by Terjual Desc;

/*
	Hasilnya adalah Biji Kopi Bubuk Robusta aceh gayo sumatra menempati peringkat ke-1 dengan penjualan 
    10k unit, disusul oleh Biji kopi Arabika Alexander Le Grape dengan penjualan 10k unit dan diikuti 
    dengan produk coffee lainnya dimana penjualan rata-rata lebih dari 1000 unit.
*/

/*
	Menampilkan Daftar Toko Dengan Akumulasi Penjualan Produk Coffee Terbanyak di Tokopedia
*/

select Nama_Toko, sum(Terjual)
FROM dataset_sql
where Terjual > 50
group by Nama_Toko
order by sum(Terjual) desc;

/*
	Hasilnya teridentifikasi bahwa toko Sakha Coffee Roastrey menjadi toko dengan akumulasi penjualaan produk 
    coffee terbanyak di tokopedia yaitu > 50 ribu unit. Disusul oleh Empo Coffee dan Second Step Coffe yang 
    masing-masing penjulannya > 25 ribu unit.  
*/

/*
	Distribusi Segmen Pasar
*/
-- Menggunakan CTE
With segmen_pasar AS ( -- CTE
	select *,
			CASE -- Melakukan peRangkingan segmen pasar pada berdasarkan tabel price
				WHEN Price < 50000 THEN 'low'
				WHEN Price > 50000 AND Price < 150000 THEN 'Medium'
                Else 'High'
			END AS Segmen_Pasar
    from dataset_sql
)
-- Didapatkan harga Tertinggi dari masing-masing Segmen Pasar
-- Max price low 49999
-- Max price medium 149500
-- Max price high 1140000

-- SELECT *
-- FROM segmen_pasar 
-- where segmen_pasar IN ('low', 'Medium','High') -- Menampilkan seluruh segmen pasar dari Tabel temporary 
-- order by segmen_pasar, Terjual Desc; -- Diurutkan terlebih dahulu secara Segmen_Pasar (default asc), jika terdapat Nilai yang sama pada Kolom Terjual maka akan diurutkan berdasarkan Descending

SELECT *
FROM segmen_pasar
where segmen_pasar = 'low'
union all
SELECT *
FROM segmen_pasar
where segmen_pasar = 'Medium'
union all 
SELECT *
FROM segmen_pasar
where segmen_pasar = 'High'
order by segmen_pasar, Terjual desc; 
/* Using UNION ALL, order by dilakukan hanya 1 kali, buka di setiap query*/

/*
	Dari data pada tabel, terlihat bahwa rentang harga mulai dari Rp 34.999 - Rp 120.000 merupakan point optimal dengan 
	tingkat pembelian paling tinggi di Tokopedia yang mencakup segmen dari low-menengah. Sementara untuk segmen harga > Rp 200.000 cenderung 
	menjangkau segmen pasar premium dengan permintaan pembelian yang lebih spesifik. hal ini membuat volume 
	penjualannya lebih rendah dibandingkan dengan segmen pasar low-medium.
*/ 

/*
	Hubungan Price terhadap Penjualan
*/ 
select Nama_produk, Jenis_Coffe, Terjual, Price
from dataset_sql
where Terjual > 1000 -- memfilter data Terjual, dimana hanya data lebih dari 1000 yang ditampilkan
order by Terjual desc, Price; /* Dilakukan pengurutan data secara bertingkat / sekunder, Pengurutan primary sort 
berdasarkan Terjual dari besar ke kecil. Kemudian di dalam setiap kelompok nilai Terjual yang identik (contoh 10k ada 2 niali) maka 
baris akan diurutkan berdasarkan Price dari nilai terendah ke nilai tertinggi.
*/

/*
	Dari data pada tabel, terlihat bahwa rentang harga mulai dari Rp 34.999 - Rp 120.000 merupakan point optimal dengan 
	tingkat pembelian paling tinggi di Tokopedia yang mencakup low segmen sampai medium segmen. Sementara untuk segmen harga lebih dari Rp 200.000 cenderung 
	menjangkau segmen pasar premium dengan permintaan pembelian yang lebih spesifik. hal ini membuat volume 
	penjualannya lebih rendah dibandingkan dengan segmen pasar low sampai medium.
*/

/*
	Daftar Toko dengan akumulasi penjualan produk Coffee terbanyak berdasatkan lokasi Toko
*/

select Nama_Toko, Lokasi_Toko, sum(Terjual)
from dataset_sql
group by Nama_Toko, Lokasi_Toko -- Mengelompokan data berdasarkan Nama Toko dan Lokasi Toko tersebut
order by sum(Terjual) desc;

/*
	Hasil setelah dilakukan aggregation berdasarkan Nama Toko dan Lokasi Toko, mayoritas toko dengan 
	penjualan terbesar berlokasi di JABODETABEK. Dengan akumulasi penjualan lebih dari 50.000 unit di salah 
	satu toko dibekasi, hal ini menunjukkan dominasi pasar di toko-toko JABODETABEK dibandingkan toko diluar 
	JABODETABEK, yang menandakan perbedaan skala permintaan pasar regional yang ekstrem.

	Hal ini menunjukkan bahwa kedekatan dengan pasar utama dan efisiensi pengiriman logistik menjadikannya 
	variabel utama, yang membuat pengirima lebih cepat dan ongkos kirim yang lebih murah. Faktor pendorong 
	lainnya yang ikut membantu meningkatkan penjualan, Reputasi, rating , harga yang komptetitif dan promosi. 
 */
 
/*
	Hubungan antara Rating dan Penjualan
*/
-- 1 Daftar produk dengan penjualan >= 1000 
select Nama_Produk, Price, Terjual As Penjualan, Rating
from dataset_sql
where Terjual >= 1000 -- Memfilter data dimana penjualan Lebih dari 1000 akan ditampilkan
order by Terjual desc, Rating -- Diurutkan berdasarkan banyaknya Penjualan secara desc terlebih dahulu, jika ada lebih dari 1 data yang memiliki penjualan yang sama. Maka akan diurutkan berdasarkan Rating secara default(asc) 
;  
-- 2 Daftar produk dengan penjualan <= 100 tetapi rating tinggi
select Nama_Produk, Price, Terjual AS Penjualan, Rating
from dataset_sql
Where Terjual > 40 AND Terjual <= 100 -- Memfilter data dimana penjualan jika > 40 dan Penjualan <= 100, maka akan bernilai True dan ditampilkan.
order by Terjual desc, Rating 
;
-- 3 Daftar produk dengan penjualan rendah tetapi rating tinggi
select Nama_Produk, Price, Terjual, Rating
from dataset_sql
Where Terjual > 1 AND Terjual <= 10 -- Memfilter data dimana penjualan jika > 1 dan Penjualan <= 10, maka akan bernilai True dan ditampilkan.
order by Terjual desc, Rating -- Rating secara default diurutkan secara asc
;

/*
	Berdasarkan dari ke-3 Daftar yang merepresentasikan distribusi penjualan dan produk coffee di Tokopedia 
	dalam menganalisis Hubungan Rating & Reputasi, didapatkan beberapa pola. Dari daftar pertama, terdapat 
	34 toko dengan volume penjualan diatas 1000 unit produk dengan rentang harga mayoritas mulai dari 
	Rp 30.000 - Rp 120.000 dan memiliki rating yang tinggi rata-rata diatas 4.5. Hal tersebut mengindikasikan 
	bahwa produk yang populer umumnya memiliki kualitas pelayanan yang baik dan pengalam belanja yang baik 
	menurut konsumen, hal ini membuat trust antara konsumen dan toko.

	Data juga menunjukkan adanya korelasi positif secara observasional antara tingginya rating dan tingginya 
	penjualan pada kelompok produk yang sudah memiliki segmen pasar dan exposure / brand awerness yang kuat.
	Namun Daftar kedua dan ketiga menunjukkan bahwa rating tinggi tidak otomatis diikuti oleh volume penjualan 
	yang tinggi, produk / toko baru dengan visibilitas rendah memiliki volumen penjualan kecil meskipun 
	ratingnya mendekati sempurna. Disisi lain, salah satu indikasinya adalah harga yang kurang kompetitif,  
	yang menjadi penghambat untuk mencapai volume penjualan lebih tinggi.

	Insight: rating yang sempurna / tinggi belum tentu mempresentasikan preferensi pasar, apabila tidak 
	disertai dengan faktor pendorong lainnya, seperti exposure/brand awerness, Review/Rating dan harga yang kompetitif. Walaupun memiliki rating tinggi, akan tetapi jika volumen penjualan dan jumlah review rendah, hal ini bisa menjadi faktor yang membuat trust customer dan minat terhadap produk yang dijual menjadi berkurang.
*/

/*
	Rasio Akumulasi Penjualan Produk Coffee berdasarkan Nama Toko
*/

-- Using Nested CTE
With 
	PeringkatToko AS ( 
		SELECT
			ROW_NUMBER() OVER (order by sum(Terjual) desc) as Rangking,
			Nama_Toko, 
			sum(Terjual) as Total_Terjual
		from 
			dataset_sql
		group by Nama_Toko
	),
    
    Lainnya AS (
		SELECT
			"Lainnya" as Nama_Toko, 
			sum(Total_Terjual) as Total_Terjual
		from 
			PeringkatToko
		where Rangking > 4 
    ),
    
    Gabung as (
		select 
			Nama_Toko, 
            Total_Terjual
		from 
			PeringkatToko 
		where 
			rangking <= 4 
		Union All
		select 
			Nama_Toko, 
			Total_Terjual
		from 
			Lainnya
    )

select 
	*,
    concat(round(Total_Terjual / (select Sum(Total_Terjual) from Gabung) * 100 , 2),"%") as Sales_Ratio
from Gabung;

/*
	Berdasarkan Rasio akumulasi total penjualan produk coffee di tokopedia, toko dengan kontribusi penjualan 
	terbesar adalah Sakha Coffee Roastrey dengan 44% dari total penjualan. Diikuti oleh Empo Coffee sebanyak 
	25%, Second Step Coffee 22%, tokokopikurawa sebanyak 7% dan kategori toko lainnya yang menyumbang 
	sebanyak 2% dari total distribusi penjualan.
*/

/*
	Sales Scale Based on Coffee Type
*/
select Jenis_Coffe,
     sum(Terjual) AS Total_Terjual
from dataset_sql
group by Jenis_Coffe;

/* 
	Hasil total penjualan berdasarkan jenis coffee, Arabica memiliki dominasi penjualan yang sangat signifikan 
	dibandingkan jenis coffee lainnya di Tokopedia. Total penjualan coffee Arabica mencapai lebih dari 6x lipat lebih besar 
	dibandingkan dengan coffee Robusta dan 9x lebih besar dari jenis coffee lainnya, sehingga dapat ditarik
	kesimpulan bahwa Arabica merupakan jenis coffee yang paling populer dan banyak diminati di platform ini.
*/

select Jenis_Coffe,
     /* FORMAT(angka, desimal, locale) -> Memformat tampilan angka agar memiliki pemisah ribuan (koma/titik) 
     atau digit desimal tertentu. Akan tetapi Fungsi ini mengembalikan nilai berupa STRING. */
     format(sum(Terjual),0) AS Total_Terjual, 
     concat(round(sum(Terjual) / (select sum(Terjual) from dataset_sql) * 100 , 2),"%") as Sales_Ratio
from dataset_sql
group by Jenis_Coffe;

/*
	Hasil dari Rasio penjualan berdasarkan jenis coffee di Tokopedia, lebih dari 3/4 total penjualan produk coffee 
    didominasi oleh jenis Arabica (77.49%). Sementara itu coffee Robusta bekontribusi terhadap total penjualan 
    produk sekitar 12.94% dan kategori coffee lainnya berkontribusi sebesar 9.57%. Perbedaan ini mengindikasikan
    bahwa jenis coffee Arabica merupakan jenis coffee yang paling populer dan banyak diminati diTokopedia.
*/