import 'package:deenverse/data/model/restourent.dart';
import 'package:deenverse/view/base/custom_app_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../controller/restourent_controller.dart';

class RestaurantScreen extends StatelessWidget {
  final dynamic appBackButton;
  RestaurantScreen({
    required this.appBackButton,
    super.key,
  });
  final controller = Get.put(RestaurantController());

  @override
  Widget build(BuildContext context) {
    controller.fetchRestaurants();

    return Scaffold(
      appBar: CustomAppBar(
        title: 'Nearby Restaurant',
        isBackButtonExist: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
              child: CircularProgressIndicator(color: Colors.green));
        }

        if (controller.restaurants.isEmpty) {
          return const Center(child: Text('No restaurants found'));
        }

        return ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: controller.restaurants.length,
          itemBuilder: (context, index) {
            final restaurant = controller.restaurants[index];
            return restaurantCard(restaurant);
            /*Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Restaurant Image
                  ClipRRect(
                    borderRadius:
                        const BorderRadius.vertical(top: Radius.circular(12)),
                    child: Image.network(
                      restaurant.image ?? '',
                      height: 180,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) =>Icon(Icons.apartment),
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name and Halal Badge
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                restaurant.name ?? '',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (restaurant.halalCertified ?? false)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: const Text(
                                  'Halal',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Address
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.location_on,
                                color: Colors.grey, size: 18),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                "${restaurant.address}, ${restaurant.city}",
                                style: const TextStyle(
                                    fontSize: 14, color: Colors.black54),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 8),

                        // Contact Info
                        Row(
                          children: [
                            const Icon(Icons.phone,
                                color: Colors.teal, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              restaurant.phone ?? '',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.email,
                                color: Colors.teal, size: 18),
                            const SizedBox(width: 6),
                            Text(
                              restaurant.email ?? '',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        // Open Website Button
                        // if (restaurant.website.isNotEmpty)
                        //   SizedBox(
                        //     width: double.infinity,
                        //     child: OutlinedButton.icon(
                        //       onPressed: () {
                        //         // open website logic
                        //       },
                        //       // icon: const Icon(Icons.open_in_browser, size: 18),
                        //       // label: const Text('Visit Website'),
                        //       // style: OutlinedButton.styleFrom(
                        //       //   foregroundColor: Colors.teal,
                        //       //   side: const BorderSide(color: Colors.teal),
                        //       //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        //       // ),
                        //     ),
                        //   ),
                      ],
                    ),
                  ),
                ],
              ),
            );*/
          },
        );
      }),
    );
  }

  restaurantCard(Restaurant restaurant) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeroImage(imageUrl: restaurant.certificationImage),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  restaurant.name ?? '',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  restaurant.description ?? '',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                const SizedBox(height: 10),
                halalaCertified(restaurant.halalCertified),
              ],
            ),
          ),
          const Divider(height: 1, thickness: 0.5),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              children: [
                infoRow(
                  Icons.location_on_outlined,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.address ?? '',
                        style: const TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${restaurant.city}, ${restaurant.state}',
                        style: TextStyle(
                            fontSize: 12, color: Colors.grey.shade500),
                      ),
                      /*const SizedBox(height: 2),
                    Text(
                      '${restaurant.latitude}°N, ${restaurant.longitude}°E',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                    ),*/
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                infoRow(
                  Icons.phone_outlined,
                  Text(
                    restaurant.phone ?? '',
                    style: TextStyle(
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                infoRow(
                  Icons.email_outlined,
                  Text(
                    restaurant.email ?? '',
                    style: TextStyle(
                      fontSize: 13,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                infoRow(
                  Icons.language_outlined,
                  restaurant.website != null
                      ? Text(
                          restaurant.website!,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.blue,
                            decoration: TextDecoration.underline,
                          ),
                        )
                      : Text(
                          'No website available',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade400,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                )
              ],
            ),
          ),
          const Divider(height: 1, thickness: 0.5),
          //_CertificationRow(imageUrl: restaurant.certificationImage),
        ],
      ),
    );
  }

  halalaCertified(bool? certified) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: certified ?? false
            ? const Color(0xFFEAF3DE)
            : const Color(0xFFFCEBEB),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: certified ?? false
              ? const Color(0xFF97C459)
              : const Color(0xFFF09595),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            certified ?? false
                ? Icons.verified_outlined
                : Icons.cancel_outlined,
            size: 14,
            color: certified ?? false
                ? const Color(0xFF3B6D11)
                : const Color(0xFFA32D2D),
          ),
          const SizedBox(width: 4),
          Text(
            certified ?? false ? 'Halal certified' : 'Not halal certified',
            style: TextStyle(
              fontSize: 12,
              color: certified ?? false
                  ? const Color(0xFF3B6D11)
                  : const Color(0xFFA32D2D),
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  infoRow(IconData icon, Widget child) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey.shade400),
        const SizedBox(width: 10),
        Expanded(child: child),
      ],
    );
  }
}

class _HeroImage extends StatelessWidget {
  final String? imageUrl;

  const _HeroImage({this.imageUrl});

  @override
  Widget build(BuildContext context) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return Image.network(
        imageUrl!,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _placeholder(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return _loadingPlaceholder();
        },
      );
    }
    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      height: 200,
      width: double.infinity,
      color: const Color(0xFFF0F0F0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.restaurant, size: 48, color: Colors.grey.shade300),
          const SizedBox(height: 8),
          Text(
            'No image available',
            style: TextStyle(fontSize: 13, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _loadingPlaceholder() {
    return Container(
      height: 200,
      width: double.infinity,
      color: const Color(0xFFF0F0F0),
      child:
          const Center(child: CircularProgressIndicator(color: Colors.green)),
    );
  }
}
