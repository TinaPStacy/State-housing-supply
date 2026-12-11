<script lang="ts">
  import StoryChapter from '$lib/StoryChapter.svelte';
  let { data } = $props();
</script>

{#key data.chapter}
  <StoryChapter chapter={data.chapter} data={data.tables} />
{/key}
