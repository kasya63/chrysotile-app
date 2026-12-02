<?php
/**
 * Plugin Name: Chrysotile — одинаковый вид редактора записей
 * Description: Экран «Добавить / изменить запись» выглядит у всех сотрудников так же, как у образцового аккаунта: порядок и расположение блоков, свёрнутые и скрытые блоки, одна или две колонки.
 * Version: 1.0.0
 *
 * Образец — пользователь из опции `chr_editor_layout_user` (по умолчанию ID 1,
 * «admin»). Чтобы поменять вид для всех, перенесите блоки в этом аккаунте —
 * у остальных изменится автоматически.
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

final class Chrysotile_Editor_Layout {

	/** Per-user screen settings of the post editor that are shared. */
	const OPTIONS = array(
		'meta-box-order_post',
		'metaboxhidden_post',
		'closedpostboxes_post',
		'screen_layout_post',
	);

	public static function boot(): void {
		foreach ( self::OPTIONS as $option ) {
			add_filter( 'get_user_option_' . $option, array( self::class, 'shared_value' ), 10, 3 );
		}
		add_action( 'admin_head-post.php', array( self::class, 'lock_layout' ) );
		add_action( 'admin_head-post-new.php', array( self::class, 'lock_layout' ) );
	}

	private static function template_user(): int {
		return (int) get_option( 'chr_editor_layout_user', 1 );
	}

	private static function applies_to( $user ): bool {
		$id = $user instanceof WP_User ? (int) $user->ID : (int) $user;
		return $id > 0 && $id !== self::template_user() && get_userdata( self::template_user() );
	}

	/** Everyone except the template user sees the template's layout. */
	public static function shared_value( $result, string $option, $user ) {
		if ( ! self::applies_to( $user ) ) {
			return $result;
		}
		$template = get_user_meta( self::template_user(), $option, true );
		return '' === $template ? $result : $template;
	}

	/**
	 * Blocks are not dragged around for other users: their changes would be
	 * replaced by the template on the next page load anyway.
	 */
	public static function lock_layout(): void {
		$screen = get_current_screen();
		if ( ! $screen || 'post' !== $screen->post_type || ! self::applies_to( get_current_user_id() ) ) {
			return;
		}
		?>
		<style>
			#poststuff .postbox .hndle,#poststuff .postbox .postbox-header{cursor:default}
			#poststuff .handle-order-higher,#poststuff .handle-order-lower{display:none}
			#screen-options-link-wrap{display:none}
		</style>
		<script>
			jQuery(function($){ setTimeout(function(){
				$('.meta-box-sortables').each(function(){ if($(this).sortable('instance')){ $(this).sortable('disable'); } });
			}, 0); });
		</script>
		<?php
	}
}

Chrysotile_Editor_Layout::boot();
