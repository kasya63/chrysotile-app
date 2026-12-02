<?php
/**
 * Plugin Name: Chrysotile — точка фокуса главного фото
 * Description: Редактор отмечает на главном фото статьи самое важное (лица, объект). Сайт и приложение обрезают фото вокруг этой точки, чтобы головы не срезались.
 * Version: 1.0.0
 *
 * Хранение: мета вложения `_chr_focal` = "x,y" (доли 0..1 от ширины и высоты).
 * Точка привязана к самой картинке, поэтому работает везде, где она стоит.
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

final class Chrysotile_Focal_Point {

	const META          = '_chr_focal';
	const NONCE         = 'chr_focal_nonce';
	const NOTICE_META   = 'chr_focal_notice_dismissed';
	const DEFAULT_X     = 0.5;
	const DEFAULT_Y     = 0.33;

	public static function boot(): void {
		add_action( 'add_meta_boxes_post', array( self::class, 'add_box' ) );
		add_action( 'save_post_post', array( self::class, 'save' ), 10, 2 );
		add_action( 'admin_notices', array( self::class, 'onboarding_notice' ) );
		add_action( 'admin_init', array( self::class, 'maybe_dismiss_notice' ) );
		add_filter( 'wp_get_attachment_image_attributes', array( self::class, 'image_attributes' ), 20, 2 );
	}

	/**
	 * Focal point of an attachment, or null when the editor has not set one.
	 *
	 * @return array{0: float, 1: float}|null
	 */
	public static function get( int $attachment_id ): ?array {
		if ( $attachment_id <= 0 ) {
			return null;
		}
		$raw = (string) get_post_meta( $attachment_id, self::META, true );
		if ( '' === $raw || false === strpos( $raw, ',' ) ) {
			return null;
		}
		list( $x, $y ) = array_map( 'floatval', explode( ',', $raw, 2 ) );
		return array( self::clamp( $x ), self::clamp( $y ) );
	}

	private static function clamp( float $v ): float {
		return max( 0.0, min( 1.0, round( $v, 3 ) ) );
	}

	// ---------------------------------------------------------------- site

	/** Adds object-position to every <img> of an attachment with a focal point. */
	public static function image_attributes( array $attr, $attachment ): array {
		if ( ! $attachment instanceof WP_Post ) {
			return $attr;
		}
		$focal = self::get( (int) $attachment->ID );
		if ( null === $focal ) {
			return $attr;
		}
		$pos   = sprintf( 'object-position:%s%% %s%%;', $focal[0] * 100, $focal[1] * 100 );
		$style = isset( $attr['style'] ) ? rtrim( (string) $attr['style'], '; ' ) . ';' : '';
		$attr['style'] = $style . $pos;
		return $attr;
	}

	// ---------------------------------------------------------------- admin

	public static function add_box(): void {
		add_meta_box(
			'chr-focal-point',
			'Точка фокуса главного фото',
			array( self::class, 'render_box' ),
			'post',
			'normal',
			'high'
		);
	}

	public static function render_box( WP_Post $post ): void {
		wp_nonce_field( 'chr_focal_save', self::NONCE );
		$thumb_id = (int) get_post_thumbnail_id( $post->ID );
		$src      = $thumb_id ? wp_get_attachment_image_src( $thumb_id, 'large' ) : false;

		echo '<div class="chr-focal-help">';
		echo '<details' . ( $thumb_id ? '' : ' open' ) . '><summary><strong>Зачем это и как пользоваться</strong></summary>';
		echo '<p>В ленте сайта и приложения фото показывается в рамке другой формы (например, 4:3 или 16:9), поэтому часть кадра обрезается. ';
		echo 'Без подсказки обрезка идёт по центру, и у людей на снимке могут срезаться головы.</p>';
		echo '<ol><li>Нажмите на фото в то место, которое важнее всего: <b>лица людей</b> или главный объект.</li>';
		echo '<li>Справа сразу видно, как фото будет выглядеть в ленте сайта и в приложении.</li>';
		echo '<li>Сохраните или обновите запись. Если не отмечать ничего — обрезка будет по центру, чуть выше середины.</li></ol>';
		echo '<p>Само фото не меняется и не обрезается на сервере — меняется только то, какая часть видна в карточках.</p>';
		echo '</details></div>';

		if ( ! $src ) {
			echo '<p class="chr-focal-empty">Сначала задайте <b>Изображение записи</b> (блок справа) и нажмите «Сохранить черновик» или «Обновить» — после этого здесь появится фото.</p>';
			return;
		}

		$focal   = self::get( $thumb_id );
		$is_set  = null !== $focal;
		$x       = $is_set ? $focal[0] : self::DEFAULT_X;
		$y       = $is_set ? $focal[1] : self::DEFAULT_Y;
		$url     = esc_url( $src[0] );
		?>
		<div class="chr-focal" data-default-x="<?php echo esc_attr( self::DEFAULT_X ); ?>" data-default-y="<?php echo esc_attr( self::DEFAULT_Y ); ?>">
			<div class="chr-focal-pick">
				<div class="chr-focal-stage" role="button" tabindex="0" aria-label="Нажмите на главное место фото">
					<img src="<?php echo $url; ?>" alt="">
					<span class="chr-focal-dot"></span>
				</div>
				<p class="chr-focal-status">
					<span class="chr-focal-label"><?php echo $is_set ? 'Точка фокуса отмечена' : 'Не отмечено — обрезка по центру, чуть выше середины'; ?></span>
					<button type="button" class="button chr-focal-reset">Сбросить</button>
				</p>
			</div>
			<div class="chr-focal-previews">
				<figure><div class="chr-prev" style="aspect-ratio:3/2;width:240px"></div><figcaption>Лента сайта</figcaption></figure>
				<figure><div class="chr-prev" style="aspect-ratio:4/3;width:120px"></div><figcaption>Приложение: карточка в списке</figcaption></figure>
				<figure><div class="chr-prev" style="aspect-ratio:16/9;width:240px"></div><figcaption>Приложение: главная новость, виджет</figcaption></figure>
			</div>
			<input type="hidden" name="chr_focal_x" value="<?php echo esc_attr( $is_set ? $x : '' ); ?>">
			<input type="hidden" name="chr_focal_y" value="<?php echo esc_attr( $is_set ? $y : '' ); ?>">
			<input type="hidden" name="chr_focal_thumb" value="<?php echo esc_attr( $thumb_id ); ?>">
		</div>
		<style>
			.chr-focal{display:flex;gap:24px;flex-wrap:wrap;align-items:flex-start}
			.chr-focal-stage{position:relative;display:inline-block;max-width:360px;cursor:crosshair;line-height:0}
			.chr-focal-stage img{max-width:360px;height:auto;display:block;border-radius:4px}
			.chr-focal-dot{position:absolute;width:28px;height:28px;margin:-14px 0 0 -14px;border-radius:50%;border:3px solid #fff;box-shadow:0 0 0 2px #154287,0 1px 4px rgba(0,0,0,.4);pointer-events:none}
			.chr-focal-status{display:flex;gap:12px;align-items:center;margin:8px 0 0}
			.chr-focal-label{color:#50575e}
			.chr-focal-previews{display:flex;flex-direction:column;gap:14px}
			.chr-focal-previews figure{margin:0}
			.chr-prev{background-size:cover;background-repeat:no-repeat;border-radius:8px;background-color:#ddd}
			.chr-focal-previews figcaption{font-size:12px;color:#50575e;margin-top:4px}
			.chr-focal-help details{background:#f0f6fc;border-left:4px solid #154287;padding:8px 12px;margin:0 0 12px}
			.chr-focal-help summary{cursor:pointer}
		</style>
		<script>
		(function(){
			var box=document.querySelector('.chr-focal'); if(!box) return;
			var stage=box.querySelector('.chr-focal-stage'), dot=box.querySelector('.chr-focal-dot');
			var ix=box.querySelector('[name=chr_focal_x]'), iy=box.querySelector('[name=chr_focal_y]');
			var label=box.querySelector('.chr-focal-label'), prevs=box.querySelectorAll('.chr-prev');
			var url=<?php echo wp_json_encode( $src[0] ); ?>;
			var dx=parseFloat(box.dataset.defaultX), dy=parseFloat(box.dataset.defaultY);
			prevs.forEach(function(p){p.style.backgroundImage='url("'+url+'")';});
			function draw(x,y){
				dot.style.left=(x*100)+'%'; dot.style.top=(y*100)+'%';
				prevs.forEach(function(p){p.style.backgroundPosition=(x*100)+'% '+(y*100)+'%';});
			}
			function set(x,y){
				x=Math.max(0,Math.min(1,x)); y=Math.max(0,Math.min(1,y));
				ix.value=x.toFixed(3); iy.value=y.toFixed(3);
				label.textContent='Точка фокуса отмечена — не забудьте обновить запись';
				draw(x,y);
			}
			stage.addEventListener('click',function(e){
				var r=stage.getBoundingClientRect();
				set((e.clientX-r.left)/r.width,(e.clientY-r.top)/r.height);
			});
			stage.addEventListener('keydown',function(e){
				var x=parseFloat(ix.value||dx), y=parseFloat(iy.value||dy), s=0.05;
				if(e.key==='ArrowLeft'){x-=s;}else if(e.key==='ArrowRight'){x+=s;}
				else if(e.key==='ArrowUp'){y-=s;}else if(e.key==='ArrowDown'){y+=s;}else{return;}
				e.preventDefault(); set(x,y);
			});
			box.querySelector('.chr-focal-reset').addEventListener('click',function(){
				ix.value=''; iy.value='';
				label.textContent='Сброшено — обрезка по центру, чуть выше середины (обновите запись)';
				draw(dx,dy);
			});
			draw(ix.value?parseFloat(ix.value):dx, iy.value?parseFloat(iy.value):dy);
		})();
		</script>
		<?php
	}

	public static function save( int $post_id, WP_Post $post ): void {
		if ( ! isset( $_POST[ self::NONCE ] )
			|| ! wp_verify_nonce( sanitize_text_field( wp_unslash( $_POST[ self::NONCE ] ) ), 'chr_focal_save' ) ) {
			return;
		}
		if ( ( defined( 'DOING_AUTOSAVE' ) && DOING_AUTOSAVE ) || wp_is_post_revision( $post_id ) ) {
			return;
		}
		if ( ! current_user_can( 'edit_post', $post_id ) ) {
			return;
		}

		// The box was rendered for this image; if the featured image changed
		// meanwhile, the point belongs to the old one — do not move it over.
		$thumb_id = (int) get_post_thumbnail_id( $post_id );
		$rendered = isset( $_POST['chr_focal_thumb'] ) ? (int) $_POST['chr_focal_thumb'] : 0;
		if ( $thumb_id <= 0 || $thumb_id !== $rendered || ! current_user_can( 'edit_post', $thumb_id ) ) {
			return;
		}

		$x = isset( $_POST['chr_focal_x'] ) ? trim( (string) wp_unslash( $_POST['chr_focal_x'] ) ) : '';
		$y = isset( $_POST['chr_focal_y'] ) ? trim( (string) wp_unslash( $_POST['chr_focal_y'] ) ) : '';
		if ( '' === $x || '' === $y || ! is_numeric( $x ) || ! is_numeric( $y ) ) {
			delete_post_meta( $thumb_id, self::META );
			return;
		}
		update_post_meta(
			$thumb_id,
			self::META,
			self::clamp( (float) $x ) . ',' . self::clamp( (float) $y )
		);
	}

	// ---------------------------------------------------------- onboarding

	/** One-time notice on the post screens for people who can edit posts. */
	public static function onboarding_notice(): void {
		if ( ! current_user_can( 'edit_posts' ) ) {
			return;
		}
		$screen = function_exists( 'get_current_screen' ) ? get_current_screen() : null;
		if ( ! $screen || 'post' !== $screen->post_type || ! in_array( $screen->base, array( 'post', 'edit' ), true ) ) {
			return;
		}
		if ( get_user_meta( get_current_user_id(), self::NOTICE_META, true ) ) {
			return;
		}
		$dismiss = wp_nonce_url( add_query_arg( 'chr_focal_dismiss', '1' ), 'chr_focal_dismiss' );
		echo '<div class="notice notice-info"><p><strong>Новое: точка фокуса главного фото.</strong> ';
		echo 'В редакторе статьи под текстом появился блок «Точка фокуса главного фото». ';
		echo 'Нажмите на фото туда, где лица или главный объект, — и в ленте сайта и в приложении фото будет обрезаться вокруг этого места, а не по центру. ';
		echo 'Это необязательно: если ничего не отмечать, всё работает как раньше.</p>';
		echo '<p><a class="button" href="' . esc_url( $dismiss ) . '">Понятно, больше не показывать</a></p></div>';
	}

	public static function maybe_dismiss_notice(): void {
		if ( empty( $_GET['chr_focal_dismiss'] ) || ! is_user_logged_in() ) {
			return;
		}
		check_admin_referer( 'chr_focal_dismiss' );
		update_user_meta( get_current_user_id(), self::NOTICE_META, 1 );
		wp_safe_redirect( remove_query_arg( array( 'chr_focal_dismiss', '_wpnonce' ) ) );
		exit;
	}
}

Chrysotile_Focal_Point::boot();
