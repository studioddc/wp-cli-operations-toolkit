<?php
/**
 * Example mu-plugin helper functions supporting safe batch operations
 * triggered through WP-CLI (for example via `wp eval-file`). Demonstrates
 * secure database handling, nonce verification for the admin-triggered
 * variant, and capability checks, in line with current WordPress Coding
 * Standards.
 */

if ( ! defined( 'ABSPATH' ) ) {
	exit;
}

/**
 * COUNTS POSTS WITH A SPECIFIC META KEY MISSING, USING A PREPARED QUERY.
 *
 * Used To Estimate The Scope Of A Bulk Meta Update Before It Runs.
 *
 * @param string $post_type Post type to check.
 * @param string $meta_key  Meta key expected to be present.
 * @return int Number of posts of the given type missing the meta key.
 */
function studioddc_count_posts_missing_meta( $post_type, $meta_key ) {
	global $wpdb;

	// Sanitize The Post Type Before Using It In The Query.
	$post_type = sanitize_key( $post_type );
	$meta_key  = sanitize_key( $meta_key );

	// Use A Prepared Statement For All Dynamic Values.
	$sql = $wpdb->prepare(
		"SELECT COUNT(p.ID)
		 FROM {$wpdb->posts} p
		 LEFT JOIN {$wpdb->postmeta} pm
		   ON p.ID = pm.post_id AND pm.meta_key = %s
		 WHERE p.post_type = %s
		   AND p.post_status = 'publish'
		   AND pm.meta_id IS NULL",
		$meta_key,
		$post_type
	);

	return (int) $wpdb->get_var( $sql );
}

/**
 * HANDLES AN ADMIN-TRIGGERED BATCH OPERATION REQUEST WITH FULL VALIDATION.
 *
 * Demonstrates Nonce Verification And Capability Checks Required Before
 * Any Admin-Facing Batch Action Is Allowed To Run.
 *
 * @param array $request Raw request data, typically $_POST.
 * @return true|WP_Error True on success, WP_Error on failure.
 */
function studioddc_handle_admin_batch_request( $request ) {
	// Verify The Nonce Before Processing Any Submitted Data.
	if ( empty( $request['studioddc_batch_nonce'] )
		|| ! wp_verify_nonce( sanitize_text_field( wp_unslash( $request['studioddc_batch_nonce'] ) ), 'studioddc_batch_action' ) ) {
		return new WP_Error( 'invalid_nonce', 'Security check failed. Please reload the page and try again.' );
	}

	// Confirm The Current User Is Allowed To Run Batch Operations.
	if ( ! current_user_can( 'manage_options' ) ) {
		return new WP_Error( 'insufficient_permissions', 'You do not have permission to perform this action.' );
	}

	$post_type = isset( $request['post_type'] ) ? sanitize_key( $request['post_type'] ) : '';

	if ( '' === $post_type || ! post_type_exists( $post_type ) ) {
		return new WP_Error( 'invalid_post_type', 'A valid post type is required.' );
	}

	// Escape Output Values When They Are Rendered Back To The Admin Screen.
	$message = sprintf(
		'Batch request accepted for post type: %s',
		esc_html( $post_type )
	);

	return true;
}
