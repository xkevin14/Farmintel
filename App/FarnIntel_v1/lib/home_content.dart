import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart' as carousel_slider;
import 'package:easy_localization/easy_localization.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  _HomeContentState createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Maiz'.tr(),
          style: TextStyle(fontSize: 34),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelStyle: TextStyle(
            fontSize: 22,
            fontFamily:
                'JosefinSans', // Aplica la fuente JosefinSans a las pestañas seleccionadas
          ),
          unselectedLabelStyle: TextStyle(
            fontSize: 19,
            fontFamily:
                'JosefinSans', // Aplica la fuente JosefinSans a las pestañas no seleccionadas
          ),
          tabs: [
            Tab(text: 'Cultivo'.tr()),
            Tab(text: 'Plagas'.tr()),
            Tab(text: 'Enfermedades'.tr()),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCultivoTab(context),
          _buildPlagasTab(context),
          _buildEnfermedadesTab(context),
        ],
      ),
    );
  }

  Widget _buildCultivoTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageCarousel(),
          const SizedBox(height: 35),
          Text('Zea mays',
              style: const TextStyle(
                  fontSize: 20, color: Color.fromARGB(255, 96, 92, 92))),
          const SizedBox(height: 16),
          Text(
            'Variedades de maíz'.tr(),
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
          ),
          Text(
            'Advanta 9139, Advanta 9313, Advanta 9735,'
            'Agri 201, Agri-350, Amylacea, Amylosaccharata, Arg 109 el pibe, Azor, Batalla sv 1035,'
            'Centella, Copa sv 3243, Das 3383, Das 3385, Dkalb 7088, Dkalb 7500, Emblema, Emblema 777,'
            'Esplendor, Everta, Hercules, Indurata, Iniap 101-blanco harinoso precoz, Iniap 102 - blanco blandito mejorado, Iniap 103 - mishqui sara,'
            'Iniap 111guagal mejorado, Iniap 122 - chaucha mejorada, Iniap 124 - mishca mejorado, Iniap 180 - maiz de alto rendimiento,'
            'Iniap 192 - chulpi mejorado, Iniap 199 - racimo de uva, Iniap h-182 almendral, Iniap h-551, Iniap h-553, Iniap h-601, Iniap h-602,'
            'Iniap h-824 lojanito, Insignia 860, Ns 70, Ns 82, Pioneer 3041, Pioneer 30k73, Pioneer p3862, Pioneer p4226, Somma, Triunfo (nb-7253),'
            'Trueno (nb-7443).',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Clima'.tr()),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ClimateCard(
                icon: Icons.thermostat,
                title: 'Temperatura'.tr(),
                value: '12°C - 32°C',
              ),
              ClimateCard(
                icon: Icons.water_drop,
                title: 'Humedad'.tr(),
                value: '40-96%',
              ),
            ],
          ),
          Row(
            children: [
              ClimateCard(
                icon: Icons.cloud,
                title: 'LLuvia'.tr(),
                value: '400-2201 mm',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _buildSectionTitle(context, 'Suelo'.tr()),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ClimateCard(
                icon: Icons.terrain,
                title: 'Pendiente'.tr(),
                value: '2-30%',
              ),
              ClimateCard(
                icon: Icons.landscape,
                title: 'Elevacion'.tr(),
                value: '15-3301 m.s.n.m.',
              ),
            ],
          ),
          Row(
            children: [
              ClimateCard(
                icon: Icons.layers,
                title: 'Profundidad'.tr(),
                value: 'más de 30 cm',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPlagasTab(BuildContext context) {
    final List<Map<String, String>> plagas = [
      {
        'image': 'assets/images/cigarrita.jpg',
        'name': 'Cigarrita del maíz (Dalbulus maidis)',
      },
      {
        'image': 'assets/images/tortuguillas.jpg',
        'name': 'Tortuguillas (Diabrotica spp)',
      },
      {
        'image': 'assets/images/barrenador.jpg',
        'name': 'Barrenador del tallo (Elasmopalpus lignosellus)',
      },
      {
        'image': 'assets/images/gusano_alambre.jpg',
        'name': 'Gusano Alambre (Epitragus sp)',
      },
      {
        'image': 'assets/images/gusano_cuerudo.jpg',
        'name': 'Gusano Cuerudo (Feltia spp)',
      },
      {
        'image': 'assets/images/gusano_elotero.jpg',
        'name': 'Gusano Elotero (Helicoverpa zea)',
      },
      {
        'image': 'assets/images/gusanogris.jpg',
        'name': 'Gusano Gris (Agrotis Segetum)',
      },
      {
        'image': 'assets/images/taladro.jpg',
        'name': 'Taladro de maíz (Ostrinia Nubialis)',
      },
      {
        'image': 'assets/images/moscasemb.jpg',
        'name': 'Mosca de los sembrados (Phorbia Platura)',
      },
      {
        'image': 'assets/images/gualpa.jpg',
        'name': 'Gallina Ciega (Phyllophaga sp)',
      },
      {
        'image': 'assets/images/pulgonv.jpg',
        'name': 'Pulgón Verde (Rhopalosiphum maidis)',
      },
      {
        'image': 'assets/images/barrrenadors.jpg',
        'name': 'Barrenador Mediterráneo (Sesamia Nonagrioides)',
      },
      {
        'image': 'assets/images/cogollero.jpg',
        'name': 'Gusano Cogollero (Spodoptera Spp)',
      },
      {
        'image': 'assets/images/diatraea.jpg',
        'name': 'Barrenador de Tallo (Diatraea Spp)',
      },
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageCarousel(), // Mantiene el carrusel de imágenes
          const SizedBox(height: 16),
          Text(
            'Variedades de maíz'.tr(),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Advanta 9139, Advanta 9313, Advanta 9735,'
            'Agri 201, Agri-350, Amylacea, Amylosaccharata, Arg 109 el pibe, Azor, Batalla sv 1035,'
            'Centella, Copa sv 3243, Das 3383, Das 3385, Dkalb 7088, Dkalb 7500, Emblema, Emblema 777,'
            'Esplendor, Everta, Hercules, Indurata, Iniap 101-blanco harinoso precoz, Iniap 102 - blanco blandito mejorado, Iniap 103 - mishqui sara,'
            'Iniap 111guagal mejorado, Iniap 122 - chaucha mejorada, Iniap 124 - mishca mejorado, Iniap 180 - maiz de alto rendimiento,'
            'Iniap 192 - chulpi mejorado, Iniap 199 - racimo de uva, Iniap h-182 almendral, Iniap h-551, Iniap h-553, Iniap h-601, Iniap h-602,'
            'Iniap h-824 lojanito, Insignia 860, Ns 70, Ns 82, Pioneer 3041, Pioneer 30k73, Pioneer p3862, Pioneer p4226, Somma, Triunfo (nb-7253),'
            'Trueno (nb-7443).',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Text(
            'Plagas comunes'.tr(),
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true, // Permite que el GridView se ajuste al contenido
            physics:
                const NeverScrollableScrollPhysics(), // Deshabilita el scroll interno
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Dos columnas
              crossAxisSpacing: 10, // Espaciado horizontal
              mainAxisSpacing: 10, // Espaciado vertical
              childAspectRatio: 1, // Relación de aspecto cuadrada
            ),
            itemCount: plagas.length,
            itemBuilder: (context, index) {
              final plaga = plagas[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: Image.asset(
                          plaga['image']!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: Text(
                        plaga['name']!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEnfermedadesTab(BuildContext context) {
    final List<Map<String, String>> plagas = [
      {
        'image': 'assets/images/1r.jpg',
        'name': 'Roya del Maíz (Puccinia Sorghi)',
      },
      {
        'image': 'assets/images/2m.jpg',
        'name': 'Mancha Grís (Cercospora sp)',
      },
      {
        'image': 'assets/images/3.jpg',
        'name':
            'Pudrición de Tallo por Antracnosis (Colletotrichum graminícola)',
      },
      {
        'image': 'assets/images/4.jpg',
        'name': 'Mancha foliar (Curvularia lunata)',
      },
      {
        'image': 'assets/images/5.jpg',
        'name': 'Podredumbre de tallo y raíz (Fusarium graminearium)',
      },
      {
        'image': 'assets/images/6.jpg',
        'name': 'Tizón foliar (Helminthosporium turcicum)',
      },
      {
        'image': 'assets/images/7.jpg',
        'name': 'Mancha de Asfalto (Phyllachora maydis, Monographella maydis)',
      },
      {
        'image': 'assets/images/8.jpg',
        'name': 'Mancha Café (Physoderma maydis)',
      },
    ];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildImageCarousel(), // Mantiene el carrusel de imágenes
          const SizedBox(height: 16),
          Text(
            'Variedades de maíz'.tr(),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Advanta 9139, Advanta 9313, Advanta 9735,'
            'Agri 201, Agri-350, Amylacea, Amylosaccharata, Arg 109 el pibe, Azor, Batalla sv 1035,'
            'Centella, Copa sv 3243, Das 3383, Das 3385, Dkalb 7088, Dkalb 7500, Emblema, Emblema 777,'
            'Esplendor, Everta, Hercules, Indurata, Iniap 101-blanco harinoso precoz, Iniap 102 - blanco blandito mejorado, Iniap 103 - mishqui sara,'
            'Iniap 111guagal mejorado, Iniap 122 - chaucha mejorada, Iniap 124 - mishca mejorado, Iniap 180 - maiz de alto rendimiento,'
            'Iniap 192 - chulpi mejorado, Iniap 199 - racimo de uva, Iniap h-182 almendral, Iniap h-551, Iniap h-553, Iniap h-601, Iniap h-602,'
            'Iniap h-824 lojanito, Insignia 860, Ns 70, Ns 82, Pioneer 3041, Pioneer 30k73, Pioneer p3862, Pioneer p4226, Somma, Triunfo (nb-7253),'
            'Trueno (nb-7443).',
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          Text(
            'Enfermedades comunes'.tr(),
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true, // Permite que el GridView se ajuste al contenido
            physics:
                const NeverScrollableScrollPhysics(), // Deshabilita el scroll interno
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2, // Dos columnas
              crossAxisSpacing: 10, // Espaciado horizontal
              mainAxisSpacing: 10, // Espaciado vertical
              childAspectRatio: 1, // Relación de aspecto cuadrada
            ),
            itemCount: plagas.length,
            itemBuilder: (context, index) {
              final plaga = plagas[index];
              return Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(12),
                          topRight: Radius.circular(12),
                        ),
                        child: Image.asset(
                          plaga['image']!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: Text(
                        plaga['name']!,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildImageCarousel() {
    final List<String> images = [
      'assets/images/maiz1.jpg',
      'assets/images/maiz2.jpg',
      'assets/images/maiz3.jpg',
      'assets/images/maiz4.jpg',
      'assets/images/maiz5.jpg',
      'assets/images/maiz6.jpg',
    ];

    return carousel_slider.CarouselSlider(
      options: carousel_slider.CarouselOptions(
        height: 200.0,
        autoPlay: true,
        enlargeCenterPage: false,
        aspectRatio: 16 / 9,
        viewportFraction: 0.9,
      ),
      items: images.map((imagePath) {
        return Builder(
          builder: (BuildContext context) {
            return Container(
              width: MediaQuery.of(context).size.width,
              margin: const EdgeInsets.symmetric(horizontal: 6.0),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(29.0),
                image: DecorationImage(
                  image: AssetImage(imagePath),
                  fit: BoxFit.cover,
                ),
              ),
            );
          },
        );
      }).toList(),
    );
  }

  Widget _buildSectionTitle(BuildContext context, String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
    );
  }
}

class ClimateCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const ClimateCard({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        elevation: 10,
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              Icon(icon, size: 46, color: Colors.green),
              const SizedBox(height: 19),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 9),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  color: Color.fromARGB(255, 97, 97, 97),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
