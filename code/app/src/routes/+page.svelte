<script lang="ts">
  import StoryChapter from '$lib/StoryChapter.svelte';
  let { data } = $props();
</script>

<StoryChapter chapter={0} {data} />
