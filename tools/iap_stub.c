/* Satın alma eklentisinin (godot-iap) Linux yer tutucusu.
 *
 * godot-iap'in yerel parçası yalnızca iPhone'da (ve Mac'te) var. Godot her açılışta projedeki .gdextension
 * dosyalarını yükler; bu bilgisayarda (bulut oturumu, Linux) kütüphane bulamayınca her testte ve botta iki
 * hata satırı basardı. Bu boş kütüphane yüklenir ve hiçbir sınıf kaydetmez: oyun satın almayı yine sahte
 * sağlayıcıyla yapar (Purchases).
 *
 * Derleme (addons/godot-iap/bin/linux/ içine):
 *   gcc -O2 -shared -fPIC -o addons/godot-iap/bin/linux/libgodot_iap_stub.so tools/iap_stub.c
 */
#include <stdint.h>

typedef struct {
	int minimum_initialization_level;
	void *userdata;
	void (*initialize)(void *userdata, int level);
	void (*deinitialize)(void *userdata, int level);
} Init;

static void nothing(void *userdata, int level) {
	(void)userdata;
	(void)level;
}

uint8_t godot_iap_entry_point(void *get_proc_address, void *library, Init *r_init) {
	(void)get_proc_address;
	(void)library;
	r_init->minimum_initialization_level = 2; /* SCENE */
	r_init->userdata = 0;
	r_init->initialize = nothing;
	r_init->deinitialize = nothing;
	return 1;
}
