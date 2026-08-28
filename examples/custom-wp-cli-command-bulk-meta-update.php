<?php
/**
 * Example custom WP-CLI command demonstrating a safe, validated bulk post
 * meta update with a mandatory dry-run mode. Register this file with
 * `wp package require /path/to/this-file` or load it from an mu-plugin
 * via WP_CLI::add_command() when WP_CLI is defined.
 *
 * Usage:
 *   wp studioddc update-meta --meta-key=_custom_field --value="Example Value" --post-type=post
 *   wp studioddc update-meta --meta-key=_custom_field --value="Example Value" --post-type=post --confirm
 */

if ( ! defined( 'WP_CLI' ) || ! WP_CLI ) {
	return;
}

/**
 * PROVIDES SAFE, VALIDATED BULK POST META UPDATES THROUGH WP-CLI.
 *
 * Demonstrates Sanitization, Capability Checks, And A Mandatory Dry-Run
 * Mode Before Any Database Write Occurs.
 */
class StudioDDC_Bulk_Meta_Command {

	/**
	 * UPDATES A SINGLE POST META KEY ACROSS ALL POSTS OF A GIVEN TYPE.
	 *
	 * Runs In Dry-Run Mode By Default And Only Writes To The Database
	 * When The Confirm Flag Is Explicitly Passed.
	 *
	 * ## OPTIONS
	 *
	 * --meta-key=<key>
	 * : The post meta key to update.
	 *
	 * --value=<value>
	 * : The new value to assign.
	 *
	 * [--post-type=<post_type>]
	 * : Post type to target. Default: post.
	 *
	 * [--confirm]
	 * : Apply the update. Without this flag, the command only reports
	 * what would change.
	 *
	 * @when after_wp_load
	 *
	 * @param array $args       Positional arguments (unused).
	 * @param array $assoc_args Associative arguments from the command line.
	 */
	public function update_meta( $args, $assoc_args ) {
		// Require Manage Options Capability Before Any Bulk Operation.
		if ( ! current_user_can( 'manage_options' ) ) {
			WP_CLI::error( 'The current user does not have permission to run bulk meta updates.' );
			return;
		}

		$meta_key  = isset( $assoc_args['meta-key'] ) ? sanitize_key( $assoc_args['meta-key'] ) : '';
		$value     = isset( $assoc_args['value'] ) ? sanitize_text_field( wp_unslash( $assoc_args['value'] ) ) : '';
		$post_type = isset( $assoc_args['post-type'] ) ? sanitize_key( $assoc_args['post-type'] ) : 'post';
		$confirm   = isset( $assoc_args['confirm'] );

		// Validate Required Arguments Before Querying The Database.
		if ( '' === $meta_key || '' === $value ) {
			WP_CLI::error( 'Both --meta-key and --value are required.' );
			return;
		}

		if ( ! post_type_exists( $post_type ) ) {
			WP_CLI::error( sprintf( 'Post type "%s" is not registered.', $post_type ) );
			return;
		}

		$post_ids = get_posts(
			array(
				'post_type'      => $post_type,
				'post_status'    => 'publish',
				'fields'         => 'ids',
				'posts_per_page' => -1,
			)
		);

		if ( empty( $post_ids ) ) {
			WP_CLI::log( 'No posts found for the given post type.' );
			return;
		}

		WP_CLI::log( sprintf( 'Mode: %s', $confirm ? 'APPLY' : 'DRY RUN' ) );

		foreach ( $post_ids as $post_id ) {
			$current_value = get_post_meta( $post_id, $meta_key, true );

			WP_CLI::log(
				sprintf(
					'Post %d: current="%s" -> new="%s"',
					$post_id,
					esc_html( (string) $current_value ),
					esc_html( $value )
				)
			);

			if ( $confirm ) {
				update_post_meta( $post_id, $meta_key, $value );
			}
		}

		if ( ! $confirm ) {
			WP_CLI::log( 'Dry run only. No changes were made. Re-run with --confirm to apply.' );
		} else {
			WP_CLI::success( 'Bulk meta update complete.' );
		}
	}
}

WP_CLI::add_command( 'studioddc', 'StudioDDC_Bulk_Meta_Command' );
