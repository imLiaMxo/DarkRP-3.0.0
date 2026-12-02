(function () {
	"use strict";

	var ICONS = {
		home: '<path d="M8.707 1.5a1 1 0 0 0-1.414 0L.646 8.146a.5.5 0 0 0 .708.708L8 2.207l6.646 6.647a.5.5 0 0 0 .708-.708L13 5.793V2.5a.5.5 0 0 0-.5-.5h-1a.5.5 0 0 0-.5.5v1.293z"/> <path d="m8 3.293 6 6V13.5a1.5 1.5 0 0 1-1.5 1.5h-9A1.5 1.5 0 0 1 2 13.5V9.293z"/>',
		play: '<path d="m11.596 8.697-6.363 3.692c-.54.313-1.233-.066-1.233-.697V4.308c0-.63.692-1.01 1.233-.696l6.363 3.692a.802.802 0 0 1 0 1.393"/>',
		diagram: '<path fill-rule="evenodd" d="M6 3.5A1.5 1.5 0 0 1 7.5 2h1A1.5 1.5 0 0 1 10 3.5v1A1.5 1.5 0 0 1 8.5 6v1H14a.5.5 0 0 1 .5.5v1a.5.5 0 0 1-1 0V8h-5v.5a.5.5 0 0 1-1 0V8h-5v.5a.5.5 0 0 1-1 0v-1A.5.5 0 0 1 2 7h5.5V6A1.5 1.5 0 0 1 6 4.5zm-6 8A1.5 1.5 0 0 1 1.5 10h1A1.5 1.5 0 0 1 4 11.5v1A1.5 1.5 0 0 1 2.5 14h-1A1.5 1.5 0 0 1 0 12.5zm6 0A1.5 1.5 0 0 1 7.5 10h1a1.5 1.5 0 0 1 1.5 1.5v1A1.5 1.5 0 0 1 8.5 14h-1A1.5 1.5 0 0 1 6 12.5zm6 0a1.5 1.5 0 0 1 1.5-1.5h1a1.5 1.5 0 0 1 1.5 1.5v1a1.5 1.5 0 0 1-1.5 1.5h-1a1.5 1.5 0 0 1-1.5-1.5z"/>',
		briefcase: '<path d="M6.5 1A1.5 1.5 0 0 0 5 2.5V3H1.5A1.5 1.5 0 0 0 0 4.5v1.384l7.614 2.03a1.5 1.5 0 0 0 .772 0L16 5.884V4.5A1.5 1.5 0 0 0 14.5 3H11v-.5A1.5 1.5 0 0 0 9.5 1zm0 1h3a.5.5 0 0 1 .5.5V3H6v-.5a.5.5 0 0 1 .5-.5"/> <path d="M0 12.5A1.5 1.5 0 0 0 1.5 14h13a1.5 1.5 0 0 0 1.5-1.5V6.85L8.129 8.947a.5.5 0 0 1-.258 0L0 6.85z"/>',
		cart: '<path d="M0 1.5A.5.5 0 0 1 .5 1H2a.5.5 0 0 1 .485.379L2.89 3H14.5a.5.5 0 0 1 .491.592l-1.5 8A.5.5 0 0 1 13 12H4a.5.5 0 0 1-.491-.408L2.01 3.607 1.61 2H.5a.5.5 0 0 1-.5-.5M5 12a2 2 0 1 0 0 4 2 2 0 0 0 0-4m7 0a2 2 0 1 0 0 4 2 2 0 0 0 0-4m-7 1a1 1 0 1 1 0 2 1 1 0 0 1 0-2m7 0a1 1 0 1 1 0 2 1 1 0 0 1 0-2"/>',
		box: '<path fill-rule="evenodd" d="M15.528 2.973a.75.75 0 0 1 .472.696v8.662a.75.75 0 0 1-.472.696l-7.25 2.9a.75.75 0 0 1-.557 0l-7.25-2.9A.75.75 0 0 1 0 12.331V3.669a.75.75 0 0 1 .471-.696L7.443.184l.01-.003.268-.108a.75.75 0 0 1 .558 0l.269.108.01.003zM10.404 2 4.25 4.461 1.846 3.5 1 3.839v.4l6.5 2.6v7.922l.5.2.5-.2V6.84l6.5-2.6v-.4l-.846-.339L8 5.961 5.596 5l6.154-2.461z"/>',
		truck: '<path d="M0 3.5A1.5 1.5 0 0 1 1.5 2h9A1.5 1.5 0 0 1 12 3.5V5h1.02a1.5 1.5 0 0 1 1.17.563l1.481 1.85a1.5 1.5 0 0 1 .329.938V10.5a1.5 1.5 0 0 1-1.5 1.5H14a2 2 0 1 1-4 0H5a2 2 0 1 1-3.998-.085A1.5 1.5 0 0 1 0 10.5zm1.294 7.456A2 2 0 0 1 4.732 11h5.536a2 2 0 0 1 .732-.732V3.5a.5.5 0 0 0-.5-.5h-9a.5.5 0 0 0-.5.5v7a.5.5 0 0 0 .294.456M12 10a2 2 0 0 1 1.732 1h.768a.5.5 0 0 0 .5-.5V8.35a.5.5 0 0 0-.11-.312l-1.48-1.85A.5.5 0 0 0 13.02 6H12zm-9 1a1 1 0 1 0 0 2 1 1 0 0 0 0-2m9 0a1 1 0 1 0 0 2 1 1 0 0 0 0-2"/>',
		bag: '<path d="M8 1a2.5 2.5 0 0 1 2.5 2.5V4h-5v-.5A2.5 2.5 0 0 1 8 1m3.5 3v-.5a3.5 3.5 0 1 0-7 0V4H1v10a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V4z"/>',
		door: '<path d="M1.5 15a.5.5 0 0 0 0 1h13a.5.5 0 0 0 0-1H13V2.5A1.5 1.5 0 0 0 11.5 1H11V.5a.5.5 0 0 0-.57-.495l-7 1A.5.5 0 0 0 3 1.5V15zM11 2h.5a.5.5 0 0 1 .5.5V15h-1zm-2.5 8c-.276 0-.5-.448-.5-1s.224-1 .5-1 .5.448.5 1-.224 1-.5 1"/>',
		crosshair: '<path d="M8.5.5a.5.5 0 0 0-1 0v.518A7 7 0 0 0 1.018 7.5H.5a.5.5 0 0 0 0 1h.518A7 7 0 0 0 7.5 14.982v.518a.5.5 0 0 0 1 0v-.518A7 7 0 0 0 14.982 8.5h.518a.5.5 0 0 0 0-1h-.518A7 7 0 0 0 8.5 1.018zm-6.48 7A6 6 0 0 1 7.5 2.02v.48a.5.5 0 0 0 1 0v-.48a6 6 0 0 1 5.48 5.48h-.48a.5.5 0 0 0 0 1h.48a6 6 0 0 1-5.48 5.48v-.48a.5.5 0 0 0-1 0v.48A6 6 0 0 1 2.02 8.5h.48a.5.5 0 0 0 0-1zM8 10a2 2 0 1 0 0-4 2 2 0 0 0 0 4"/>',
		chat: '<path d="M8 15c4.418 0 8-3.134 8-7s-3.582-7-8-7-8 3.134-8 7c0 1.76.743 3.37 1.97 4.6-.097 1.016-.417 2.13-.771 2.966-.079.186.074.394.273.362 2.256-.37 3.597-.938 4.18-1.234A9 9 0 0 0 8 15"/>',
		cursor: '<path d="M14.082 2.182a.5.5 0 0 1 .103.557L8.528 15.467a.5.5 0 0 1-.917-.007L5.57 10.694.803 8.652a.5.5 0 0 1-.006-.916l12.728-5.657a.5.5 0 0 1 .556.103z"/>',
		translate: '<path d="M4.545 6.714 4.11 8H3l1.862-5h1.284L8 8H6.833l-.435-1.286zm1.634-.736L5.5 3.956h-.049l-.679 2.022z"/> <path d="M0 2a2 2 0 0 1 2-2h7a2 2 0 0 1 2 2v3h3a2 2 0 0 1 2 2v7a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2v-3H2a2 2 0 0 1-2-2zm2-1a1 1 0 0 0-1 1v7a1 1 0 0 0 1 1h7a1 1 0 0 0 1-1V2a1 1 0 0 0-1-1zm7.138 9.995q.289.451.63.846c-.748.575-1.673 1.001-2.768 1.292.178.217.451.635.555.867 1.125-.359 2.08-.844 2.886-1.494.777.665 1.739 1.165 2.93 1.472.133-.254.414-.673.629-.89-1.125-.253-2.057-.694-2.82-1.284.681-.747 1.222-1.651 1.621-2.757H14V8h-3v1.047h.765c-.318.844-.74 1.546-1.272 2.13a6 6 0 0 1-.415-.492 2 2 0 0 1-.94.31"/>',
		code: '<path d="M10.478 1.647a.5.5 0 1 0-.956-.294l-4 13a.5.5 0 0 0 .956.294zM4.854 4.146a.5.5 0 0 1 0 .708L1.707 8l3.147 3.146a.5.5 0 0 1-.708.708l-3.5-3.5a.5.5 0 0 1 0-.708l3.5-3.5a.5.5 0 0 1 .708 0m6.292 0a.5.5 0 0 0 0 .708L14.293 8l-3.147 3.146a.5.5 0 0 0 .708.708l3.5-3.5a.5.5 0 0 0 0-.708l-3.5-3.5a.5.5 0 0 0-.708 0"/>',
		lightning: '<path d="M5.52.359A.5.5 0 0 1 6 0h4a.5.5 0 0 1 .474.658L8.694 6H12.5a.5.5 0 0 1 .395.807l-7 9a.5.5 0 0 1-.873-.454L6.823 9.5H3.5a.5.5 0 0 1-.48-.641z"/>',
		plug: '<path d="M6 0a.5.5 0 0 1 .5.5V3h3V.5a.5.5 0 0 1 1 0V3h1a.5.5 0 0 1 .5.5v3A3.5 3.5 0 0 1 8.5 10c-.002.434-.01.845-.04 1.22-.041.514-.126 1.003-.317 1.424a2.08 2.08 0 0 1-.97 1.028C6.725 13.9 6.169 14 5.5 14c-.998 0-1.61.33-1.974.718A1.92 1.92 0 0 0 3 16H2c0-.616.232-1.367.797-1.968C3.374 13.42 4.261 13 5.5 13c.581 0 .962-.088 1.218-.219.241-.123.4-.3.514-.55.121-.266.193-.621.23-1.09.027-.34.035-.718.037-1.141A3.5 3.5 0 0 1 4 6.5v-3a.5.5 0 0 1 .5-.5h1V.5A.5.5 0 0 1 6 0"/>',
		palette: '<path d="M12.433 10.07C14.133 10.585 16 11.15 16 8a8 8 0 1 0-8 8c1.996 0 1.826-1.504 1.649-3.08-.124-1.101-.252-2.237.351-2.92.465-.527 1.42-.237 2.433.07M8 5a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3m4.5 3a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3M5 6.5a1.5 1.5 0 1 1-3 0 1.5 1.5 0 0 1 3 0m.5 6.5a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3"/>',
		terminal: '<path d="M0 3a2 2 0 0 1 2-2h12a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H2a2 2 0 0 1-2-2zm9.5 5.5h-3a.5.5 0 0 0 0 1h3a.5.5 0 0 0 0-1m-6.354-.354a.5.5 0 1 0 .708.708l2-2a.5.5 0 0 0 0-.708l-2-2a.5.5 0 1 0-.708.708L4.793 6.5z"/>',
		refresh: '<path d="M11.534 7h3.932a.25.25 0 0 1 .192.41l-1.966 2.36a.25.25 0 0 1-.384 0l-1.966-2.36a.25.25 0 0 1 .192-.41m-11 2h3.932a.25.25 0 0 0 .192-.41L2.692 6.23a.25.25 0 0 0-.384 0L.342 8.59A.25.25 0 0 0 .534 9"/> <path fill-rule="evenodd" d="M8 3c-1.552 0-2.94.707-3.857 1.818a.5.5 0 1 1-.771-.636A6.002 6.002 0 0 1 13.917 7H12.9A5 5 0 0 0 8 3M3.1 9a5.002 5.002 0 0 0 8.757 2.182.5.5 0 1 1 .771.636A6.002 6.002 0 0 1 2.083 9z"/>',
		braces: '<path d="M2.114 8.063V7.9c1.005-.102 1.497-.615 1.497-1.6V4.503c0-1.094.39-1.538 1.354-1.538h.273V2h-.376C3.25 2 2.49 2.759 2.49 4.352v1.524c0 1.094-.376 1.456-1.49 1.456v1.299c1.114 0 1.49.362 1.49 1.456v1.524c0 1.593.759 2.352 2.372 2.352h.376v-.964h-.273c-.964 0-1.354-.444-1.354-1.538V9.663c0-.984-.492-1.497-1.497-1.6M13.886 7.9v.163c-1.005.103-1.497.616-1.497 1.6v1.798c0 1.094-.39 1.538-1.354 1.538h-.273v.964h.376c1.613 0 2.372-.759 2.372-2.352v-1.524c0-1.094.376-1.456 1.49-1.456V7.332c-1.114 0-1.49-.362-1.49-1.456V4.352C13.51 2.759 12.75 2 11.138 2h-.376v.964h.273c.964 0 1.354.444 1.354 1.538V6.3c0 .984.492 1.497 1.497 1.6"/>',
		broadcast: '<path d="M3.05 3.05a7 7 0 0 0 0 9.9.5.5 0 0 1-.707.707 8 8 0 0 1 0-11.314.5.5 0 0 1 .707.707m2.122 2.122a4 4 0 0 0 0 5.656.5.5 0 1 1-.708.708 5 5 0 0 1 0-7.072.5.5 0 0 1 .708.708m5.656-.708a.5.5 0 0 1 .708 0 5 5 0 0 1 0 7.072.5.5 0 1 1-.708-.708 4 4 0 0 0 0-5.656.5.5 0 0 1 0-.708m2.122-2.12a.5.5 0 0 1 .707 0 8 8 0 0 1 0 11.313.5.5 0 0 1-.707-.707 7 7 0 0 0 0-9.9.5.5 0 0 1 0-.707zM10 8a2 2 0 1 1-4 0 2 2 0 0 1 4 0"/>',
		sliders: '<path fill-rule="evenodd" d="M11.5 2a1.5 1.5 0 1 0 0 3 1.5 1.5 0 0 0 0-3M9.05 3a2.5 2.5 0 0 1 4.9 0H16v1h-2.05a2.5 2.5 0 0 1-4.9 0H0V3zM4.5 7a1.5 1.5 0 1 0 0 3 1.5 1.5 0 0 0 0-3M2.05 8a2.5 2.5 0 0 1 4.9 0H16v1H6.95a2.5 2.5 0 0 1-4.9 0H0V8zm9.45 4a1.5 1.5 0 1 0 0 3 1.5 1.5 0 0 0 0-3m-2.45 1a2.5 2.5 0 0 1 4.9 0H16v1h-2.05a2.5 2.5 0 0 1-4.9 0H0v-1z"/>',
		slash: '<path d="M2 0a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V2a2 2 0 0 0-2-2zm9.354 5.354-6 6a.5.5 0 0 1-.708-.708l6-6a.5.5 0 0 1 .708.708"/>',
		shield: '<path d="M5.072.56C6.157.265 7.31 0 8 0s1.843.265 2.928.56c1.11.3 2.229.655 2.887.87a1.54 1.54 0 0 1 1.044 1.262c.596 4.477-.787 7.795-2.465 9.99a11.8 11.8 0 0 1-2.517 2.453 7 7 0 0 1-1.048.625c-.28.132-.581.24-.829.24s-.548-.108-.829-.24a7 7 0 0 1-1.048-.625 11.8 11.8 0 0 1-2.517-2.453C1.928 10.487.545 7.169 1.141 2.692A1.54 1.54 0 0 1 2.185 1.43 63 63 0 0 1 5.072.56"/>',
		puzzle: '<path d="M3.112 3.645A1.5 1.5 0 0 1 4.605 2H7a.5.5 0 0 1 .5.5v.382c0 .696-.497 1.182-.872 1.469a.5.5 0 0 0-.115.118l-.012.025L6.5 4.5v.003l.003.01q.005.015.036.053a.9.9 0 0 0 .27.194C7.09 4.9 7.51 5 8 5c.492 0 .912-.1 1.19-.24a.9.9 0 0 0 .271-.194.2.2 0 0 0 .036-.054l.003-.01v-.008l-.012-.025a.5.5 0 0 0-.115-.118c-.375-.287-.872-.773-.872-1.469V2.5A.5.5 0 0 1 9 2h2.395a1.5 1.5 0 0 1 1.493 1.645L12.645 6.5h.237c.195 0 .42-.147.675-.48.21-.274.528-.52.943-.52.568 0 .947.447 1.154.862C15.877 6.807 16 7.387 16 8s-.123 1.193-.346 1.638c-.207.415-.586.862-1.154.862-.415 0-.733-.246-.943-.52-.255-.333-.48-.48-.675-.48h-.237l.243 2.855A1.5 1.5 0 0 1 11.395 14H9a.5.5 0 0 1-.5-.5v-.382c0-.696.497-1.182.872-1.469a.5.5 0 0 0 .115-.118l.012-.025.001-.006v-.003l-.003-.01a.2.2 0 0 0-.036-.053.9.9 0 0 0-.27-.194C8.91 11.1 8.49 11 8 11s-.912.1-1.19.24a.9.9 0 0 0-.271.194.2.2 0 0 0-.036.054l-.003.01v.002l.001.006.012.025c.016.027.05.068.115.118.375.287.872.773.872 1.469v.382a.5.5 0 0 1-.5.5H4.605a1.5 1.5 0 0 1-1.493-1.645L3.356 9.5h-.238c-.195 0-.42.147-.675.48-.21.274-.528.52-.943.52-.568 0-.947-.447-1.154-.862C.123 9.193 0 8.613 0 8s.123-1.193.346-1.638C.553 5.947.932 5.5 1.5 5.5c.415 0 .733.246.943.52.255.333.48.48.675.48h.238z"/>',
		search: '<path d="M11.742 10.344a6.5 6.5 0 1 0-1.397 1.398h-.001q.044.06.098.115l3.85 3.85a1 1 0 0 0 1.415-1.414l-3.85-3.85a1 1 0 0 0-.115-.1zM12 6.5a5.5 5.5 0 1 1-11 0 5.5 5.5 0 0 1 11 0"/>',
		copy: '<path d="M4 1.5H3a2 2 0 0 0-2 2V14a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2V3.5a2 2 0 0 0-2-2h-1v1h1a1 1 0 0 1 1 1V14a1 1 0 0 1-1 1H3a1 1 0 0 1-1-1V3.5a1 1 0 0 1 1-1h1z"/> <path d="M9.5 1a.5.5 0 0 1 .5.5v1a.5.5 0 0 1-.5.5h-3a.5.5 0 0 1-.5-.5v-1a.5.5 0 0 1 .5-.5zm-3-1A1.5 1.5 0 0 0 5 1.5v1A1.5 1.5 0 0 0 6.5 4h3A1.5 1.5 0 0 0 11 2.5v-1A1.5 1.5 0 0 0 9.5 0z"/>',
		check: '<path d="M12.736 3.97a.733.733 0 0 1 1.047 0c.286.289.29.756.01 1.05L7.88 12.01a.733.733 0 0 1-1.065.02L3.217 8.384a.757.757 0 0 1 0-1.06.733.733 0 0 1 1.047 0l3.052 3.093 5.4-6.425z"/>',
		menu: '<path fill-rule="evenodd" d="M2.5 12a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5m0-4a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5m0-4a.5.5 0 0 1 .5-.5h10a.5.5 0 0 1 0 1H3a.5.5 0 0 1-.5-.5"/>',
		grid: '<path d="M1 2.5A1.5 1.5 0 0 1 2.5 1h3A1.5 1.5 0 0 1 7 2.5v3A1.5 1.5 0 0 1 5.5 7h-3A1.5 1.5 0 0 1 1 5.5zm8 0A1.5 1.5 0 0 1 10.5 1h3A1.5 1.5 0 0 1 15 2.5v3A1.5 1.5 0 0 1 13.5 7h-3A1.5 1.5 0 0 1 9 5.5zm-8 8A1.5 1.5 0 0 1 2.5 9h3A1.5 1.5 0 0 1 7 10.5v3A1.5 1.5 0 0 1 5.5 15h-3A1.5 1.5 0 0 1 1 13.5zm8 0A1.5 1.5 0 0 1 10.5 9h3a1.5 1.5 0 0 1 1.5 1.5v3a1.5 1.5 0 0 1-1.5 1.5h-3A1.5 1.5 0 0 1 9 13.5z"/>',
		hammer: '<path d="M9.972 2.508a.5.5 0 0 0-.16-.556l-.178-.129a5 5 0 0 0-2.076-.783C6.215.862 4.504 1.229 2.84 3.133H1.786a.5.5 0 0 0-.354.147L.146 4.567a.5.5 0 0 0 0 .706l2.571 2.579a.5.5 0 0 0 .708 0l1.286-1.29a.5.5 0 0 0 .146-.353V5.57l8.387 8.873A.5.5 0 0 0 14 14.5l1.5-1.5a.5.5 0 0 0 .017-.689l-9.129-8.63c.747-.456 1.772-.839 3.112-.839a.5.5 0 0 0 .472-.334"/>',
		dot: '<path d="M8 9.5a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3"/>',
	};

	var SIDEBAR = "wiki/sidebar.md";
	var HOME = "README";
	var SITE = "DarkRP Wiki";
	var RESULT_LIMIT = 14;
	var SNIPPET_BEFORE = 50;
	var SNIPPET_AFTER = 110;

	var BADGES = {
		Server: "info",
		Client: "orange",
		Shared: "success",
		notification: "muted",
		query: "warning",
		filter: "purple"
	};

	var CALLOUTS = {
		Warning: "warning",
		Important: "warning",
		Danger: "danger"
	};

	var LUA = /(--\[\[[\s\S]*?\]\]|--[^\n]*)|("(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])*'|\[\[[\s\S]*?\]\])|\b(\d+(?:\.\d+)?)\b|\b(local|function|end|if|then|else|elseif|for|in|do|while|repeat|until|return|not|and|or|break)\b|\b(true|false|nil)\b|([A-Za-z_][A-Za-z0-9_]*)(?=\s*\()/g;

	var cache = {};
	var pages = [];
	var groups = [];
	var current = { page: null, anchor: null };
	var searchIndex = null;
	var activeResult = -1;

	var elements = {
		nav: document.getElementById("nav"),
		rail: document.getElementById("rail"),
		article: document.getElementById("article"),
		content: document.getElementById("content"),
		outline: document.getElementById("outline"),
		pager: document.getElementById("pager"),
		subtitle: document.getElementById("subtitle"),
		input: document.getElementById("search-input"),
		results: document.getElementById("search-results")
	};

	function icon(name) {
		return '<svg viewBox="0 0 16 16" aria-hidden="true">' + (ICONS[name] || ICONS.dot) + "</svg>";
	}

	function escapeHtml(text) {
		return text.replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
	}

	function slugify(text) {
		return text.toLowerCase().replace(/<[^>]+>/g, "").replace(/[^\w\s.-]/g, "").trim().replace(/[\s.]+/g, "-");
	}

	function load(path) {
		if (cache[path]) {
			return cache[path];
		}

		if (window.WIKI_BUNDLE) {
			cache[path] = window.WIKI_BUNDLE[path] === undefined
				? Promise.reject(new Error("missing"))
				: Promise.resolve(window.WIKI_BUNDLE[path]);

			return cache[path];
		}

		cache[path] = fetch(path).then(function (response) {
			if (!response.ok) {
				throw new Error(String(response.status));
			}

			return response.text();
		});

		return cache[path];
	}

	function normalize(path) {
		var parts = [];

		path.split("/").forEach(function (part) {
			if (part === "..") {
				parts.pop();
			} else if (part !== "." && part !== "") {
				parts.push(part);
			}
		});

		return parts.join("/");
	}

	function escapes(base, href) {
		var depth = base.split("/").filter(Boolean).length;
		var climbs = (href.match(/\.\.\//g) || []).length;

		return climbs > depth;
	}

	function resolveLink(base, page, href) {
		var external = /^[a-z][a-z0-9+.-]*:|^\/\//i.test(href);
		var hash = href.indexOf("#");
		var anchor = hash === -1 ? "" : href.slice(hash + 1);
		var path = hash === -1 ? href : href.slice(0, hash);

		if (external || escapes(base, path)) {
			return { href: href, external: true };
		}

		if (path === "") {
			return { href: "#/" + page + "@" + anchor };
		}

		if (/\.md$/i.test(path)) {
			return { href: "#/" + normalize(base + path).replace(/\.md$/i, "") + (anchor ? "@" + anchor : "") };
		}

		return { href: normalize(base + path), external: true };
	}

	function assetUrl(base, source) {
		var path = normalize(base + source);

		if (/^[a-z][a-z0-9+.-]*:|^\/\//i.test(source)) {
			return source;
		}

		return (window.WIKI_ASSETS && window.WIKI_ASSETS[path]) || path;
	}

	function inline(text, context) {
		var codes = [];

		text = text.replace(/`([^`]+)`/g, function (_, code) {
			codes.push(code);

			return "\u0000" + (codes.length - 1) + "\u0000";
		});

		text = escapeHtml(text);

		text = text.replace(/!\[([^\]]*)\]\(([^)\s]+)\)/g, function (_, alt, source) {
			return '<img src="' + assetUrl(context.base, source) + '" alt="' + alt + '" loading="lazy">';
		});

		text = text.replace(/\[([^\]]+)\]\(([^)\s]+)(?:\s+&quot;[^&]*&quot;)?\)/g, function (_, label, href) {
			var link = resolveLink(context.base, context.page, href.replace(/&amp;/g, "&"));
			var attributes = link.external ? ' target="_blank" rel="noopener"' : "";

			return '<a href="' + link.href + '"' + attributes + ">" + label + "</a>";
		});

		text = text.replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>");
		text = text.replace(/(^|[\s(])\*([^*\s][^*]*)\*(?=[\s).,;:!?]|$)/g, "$1<em>$2</em>");

		return text.replace(/\u0000(\d+)\u0000/g, function (_, index) {
			return "<code>" + escapeHtml(codes[Number(index)]) + "</code>";
		});
	}

	function highlightLua(code) {
		var output = "";
		var last = 0;

		code.replace(LUA, function (match, comment, string, number, keyword, constant, call, offset) {
			var kind = comment ? "comment" : string ? "string" : number ? "number" : keyword ? "keyword" : constant ? "constant" : "call";

			output += escapeHtml(code.slice(last, offset)) + '<span class="token-' + kind + '">' + escapeHtml(match) + "</span>";
			last = offset + match.length;

			return match;
		});

		return output + escapeHtml(code.slice(last));
	}

	function codeBlock(code, language) {
		var body = language === "lua" ? highlightLua(code) : escapeHtml(code);
		var label = language ? '<span class="code-language">' + escapeHtml(language) + "</span>" : "";

		return '<div class="code"><div class="code-bar">' + label +
			'<button class="icon-button copy" type="button" aria-label="Copy">' + icon("copy") + "</button></div>" +
			"<pre><code>" + body + "</code></pre></div>";
	}

	function splitRow(line) {
		var cells = line.replace(/\\\|/g, "\u0001").trim().replace(/^\|/, "").replace(/\|$/, "").split("|");

		return cells.map(function (cell) {
			return cell.replace(/\u0001/g, "|").trim();
		});
	}

	function badgeCell(text) {
		var parts = text.split(/,\s*/);
		var known = parts.every(function (part) {
			return BADGES[part] !== undefined;
		});

		if (!known) {
			return null;
		}

		return parts.map(function (part) {
			return '<span class="badge badge-' + BADGES[part] + '">' + part + "</span>";
		}).join("");
	}

	function renderTable(header, rows, context) {
		var html = '<div class="table-wrap"><table><thead><tr>';

		header.forEach(function (cell) {
			html += "<th>" + inline(cell, context) + "</th>";
		});

		html += "</tr></thead><tbody>";

		rows.forEach(function (row) {
			html += "<tr>";

			row.forEach(function (cell) {
				html += "<td>" + (badgeCell(cell) || inline(cell, context)) + "</td>";
			});

			html += "</tr>";
		});

		return html + "</tbody></table></div>";
	}

	function renderCards(items, context) {
		var html = '<ul class="cards">';

		items.forEach(function (item) {
			var match = item.text.match(/^\[([^\]]+)\]\(([^)\s]+)\)\s*:?\s*(.*)$/);

			if (!match) {
				html += "<li>" + inline(item.text, context) + "</li>";

				return;
			}

			var link = resolveLink(context.base, context.page, match[2]);

			html += '<li><a class="card-link" href="' + link.href + '"><strong>' + inline(match[1], context) +
				"</strong><span>" + inline(match[3], context) + "</span></a></li>";
		});

		return html + "</ul>";
	}

	function renderList(items, context) {
		var ordered = items[0].ordered;
		var html = ordered ? "<ol>" : "<ul>";

		items.forEach(function (item) {
			html += "<li>" + inline(item.text, context) + (item.children.length ? renderList(item.children, context) : "") + "</li>";
		});

		return html + (ordered ? "</ol>" : "</ul>");
	}

	function isBlockStart(lines, index) {
		var line = lines[index];

		return /^\s*$/.test(line) || /^(```|~~~)/.test(line) || /^#{1,4}\s/.test(line) || /^>\s?/.test(line) ||
			/^\s*([-*+]|\d+\.)\s+/.test(line) || /^(-{3,}|\*{3,})\s*$/.test(line) || /^<(!--|div )/.test(line.trim());
	}

	function isTableStart(lines, index) {
		var next = lines[index + 1];

		return lines[index].indexOf("|") !== -1 && next !== undefined && /^\s*\|?\s*:?-{2,}:?\s*(\||$)/.test(next);
	}

	function readList(lines, index) {
		var root = [];
		var stack = [{ indent: -1, children: root }];

		while (index < lines.length) {
			var match = lines[index].match(/^(\s*)([-*+]|\d+\.)\s+(.*)$/);

			if (!match) {
				var continues = /^\s{2,}\S/.test(lines[index]) && stack.length > 1;

				if (!continues) {
					break;
				}

				stack[stack.length - 1].text += " " + lines[index].trim();
				index += 1;
				continue;
			}

			var indent = match[1].replace(/\t/g, "    ").length;
			var item = { indent: indent, ordered: /\d/.test(match[2]), text: match[3], children: [] };

			while (stack.length > 1 && stack[stack.length - 1].indent >= indent) {
				stack.pop();
			}

			stack[stack.length - 1].children.push(item);
			stack.push(item);
			index += 1;
		}

		return { items: root, next: index };
	}

	function renderMarkdown(source, context) {
		var lines = source.replace(/\r\n?/g, "\n").split("\n");
		var html = "";
		var index = 0;
		var cards = false;
		var slugs = {};

		function headingId(text) {
			var slug = slugify(text) || "section";
			var count = slugs[slug] || 0;

			slugs[slug] = count + 1;

			return count ? slug + "-" + count : slug;
		}

		while (index < lines.length) {
			var line = lines[index];
			var fence = line.match(/^(```|~~~)\s*([\w-]*)\s*$/);
			var heading = line.match(/^(#{1,4})\s+(.*?)\s*#*$/);

			if (fence) {
				var code = [];

				index += 1;

				while (index < lines.length && lines[index].indexOf(fence[1]) !== 0) {
					code.push(lines[index]);
					index += 1;
				}

				html += codeBlock(code.join("\n"), fence[2]);
				index += 1;
			} else if (/^\s*$/.test(line)) {
				index += 1;
			} else if (/^<div class="github-only">/.test(line.trim())) {
				while (index < lines.length && lines[index].indexOf("</div>") === -1) {
					index += 1;
				}

				index += 1;
			} else if (/^<!--/.test(line.trim())) {
				var tool = line.match(/tool:\s*([a-z-]+)/);

				if (tool) {
					html += '<div class="tool" data-tool="' + tool[1] + '"></div>';
				}

				cards = cards || /cards/.test(line);
				index += 1;
			} else if (heading) {
				var level = heading[1].length;
				var id = headingId(heading[2]);
				var anchor = level > 1 ? '<a class="heading-anchor" href="#/' + context.page + "@" + id + '" aria-label="Link to this section">#</a>' : "";

				html += "<h" + level + ' id="' + id + '">' + inline(heading[2], context) + anchor + "</h" + level + ">";
				index += 1;
			} else if (/^(-{3,}|\*{3,})\s*$/.test(line)) {
				html += "<hr>";
				index += 1;
			} else if (isTableStart(lines, index)) {
				var header = splitRow(line);
				var rows = [];

				index += 2;

				while (index < lines.length && lines[index].indexOf("|") !== -1 && !/^\s*$/.test(lines[index])) {
					rows.push(splitRow(lines[index]));
					index += 1;
				}

				html += renderTable(header, rows, context);
			} else if (/^>\s?/.test(line)) {
				var quote = [];

				while (index < lines.length && /^>\s?/.test(lines[index])) {
					quote.push(lines[index].replace(/^>\s?/, ""));
					index += 1;
				}

				var label = quote.join(" ").match(/^\*\*([A-Za-z]+)\*\*/);

				html += '<div class="callout ' + ((label && CALLOUTS[label[1]]) || "") + '">' + renderMarkdown(quote.join("\n"), context) + "</div>";
			} else if (/^\s*([-*+]|\d+\.)\s+/.test(line)) {
				var list = readList(lines, index);

				html += cards ? renderCards(list.items, context) : renderList(list.items, context);
				cards = false;
				index = list.next;
			} else {
				var paragraph = [line];

				index += 1;

				while (index < lines.length && !isBlockStart(lines, index) && !isTableStart(lines, index)) {
					paragraph.push(lines[index]);
					index += 1;
				}

				html += "<p>" + inline(paragraph.join(" "), context) + "</p>";
			}
		}

		return html;
	}

	var CONVERTER_STORAGE = "darkrp-wiki-converter";
	var CONVERTER_DELAY = 180;

	var CONVERTER_EXAMPLE = [
		"TEAM_FIREFIGHTER = DarkRP.createJob(\"Fire Fighter\", {",
		"    color = Color(255, 80, 0, 255),",
		"    model = {\"models/player/group03/male_01.mdl\", \"models/player/group03/male_02.mdl\"},",
		"    description = [[Put out fires and rescue people.]],",
		"    weapons = {\"door_ram\", \"pocket\"},",
		"    command = \"firefighter\",",
		"    max = 3,",
		"    salary = 60,",
		"    admin = 0,",
		"    vote = false,",
		"    hasLicense = false,",
		"    category = \"Emergency Services\",",
		"    customCheck = function(ply) return ply:Team() == TEAM_CITIZEN end,",
		"    PlayerSpawn = function(ply) ply:SetArmor(50) end,",
		"})",
		"",
		"GAMEMODE.CivilProtection = {",
		"    [TEAM_POLICE] = true,",
		"    [TEAM_CHIEF] = true,",
		"    [TEAM_MAYOR] = true,",
		"}",
		"",
		"DarkRP.createShipment(\"Desert eagle\", {",
		"    model = \"models/weapons/w_pist_deagle.mdl\",",
		"    entity = \"weapon_deagle2\",",
		"    price = 215,",
		"    amount = 10,",
		"    separate = true,",
		"    pricesep = 215,",
		"    noship = false,",
		"    allowed = {TEAM_GUN},",
		"    category = \"Pistols\",",
		"})",
		"",
		"DarkRP.createEntity(\"Drug lab\", {",
		"    ent = \"drug_lab\",",
		"    model = \"models/props_lab/crematorcase.mdl\",",
		"    price = 400,",
		"    max = 3,",
		"    cmd = \"buydruglab\",",
		"    allowed = {TEAM_GANG, TEAM_MOB},",
		"})",
		"",
		"AddDoorGroup(\"Firemen only\", TEAM_FIREFIGHTER)",
		"",
		"GM.Config.startingmoney = 1000",
		"GM.Config.maxdoors = 5"
	].join("\n");

	var NOTE_BADGES = { changed: "info", dropped: "danger", check: "warning" };

	function stored(key) {
		try {
			return window.localStorage.getItem(key) || "";
		} catch (error) {
			return "";
		}
	}

	function store(key, value) {
		try {
			window.localStorage.setItem(key, value);
		} catch (error) {
			return;
		}
	}

	function noteText(text) {
		return escapeHtml(text).replace(/`([^`]+)`/g, "<code>$1</code>");
	}

	function converterTool(root) {
		root.innerHTML = '<div class="converter"><div class="converter-pane"><div class="tool-bar"><span class="tool-caption">DarkRP 2 code</span>' +
			'<span class="tool-actions"><button class="button" type="button" data-action="example">Load example</button>' +
			'<button class="button ghost" type="button" data-action="clear">Clear</button></span></div>' +
			'<textarea spellcheck="false" placeholder="Paste jobs.lua, shipments.lua, entities.lua, settings.lua or all of them"></textarea>' +
			'<div class="tool-summary"></div><div class="converter-notes"></div></div><div class="converter-pane converter-output"></div></div>';

		var input = root.querySelector("textarea");
		var summary = root.querySelector(".tool-summary");
		var notes = root.querySelector(".converter-notes");
		var output = root.querySelector(".converter-output");
		var timer = null;

		function render() {
			var source = input.value;
			var result = window.DarkRPConverter.convert(source);
			var counts = { changed: 0, dropped: 0, check: 0 };

			store(CONVERTER_STORAGE, source);

			result.notes.forEach(function (note) {
				counts[note.level] += 1;
			});

			output.innerHTML = result.files.map(function (file) {
				return '<div class="tool-bar"><span class="tool-caption">' + escapeHtml(file.path) + "</span></div>" + codeBlock(file.code.replace(/\n$/, ""), "lua");
			}).join("") || '<div class="notice tool-empty">' + (source.trim() === "" ? "Converted files appear here as you type." : "Nothing in that looks like a DarkRP 2 definition.") + "</div>";

			summary.textContent = result.files.length === 0 ? "" :
				result.files.length + (result.files.length === 1 ? " file" : " files") + " · " + counts.check + " to check · " + counts.changed + " changed · " + counts.dropped + " dropped";

			notes.innerHTML = result.notes.map(function (note) {
				return '<div class="note"><span class="badge badge-' + NOTE_BADGES[note.level] + '">' + note.level + '</span><span class="note-line">' +
					(note.line ? "line " + note.line : "") + '</span><span class="note-text">' + noteText(note.text) + "</span></div>";
			}).join("");
		}

		input.addEventListener("input", function () {
			clearTimeout(timer);
			timer = setTimeout(render, CONVERTER_DELAY);
		});

		root.addEventListener("click", function (event) {
			var button = event.target.closest("[data-action]");

			if (!button) {
				return;
			}

			input.value = button.getAttribute("data-action") === "example" ? CONVERTER_EXAMPLE : "";
			input.focus();
			input.setSelectionRange(0, 0);
			input.scrollTop = 0;
			render();
		});

		input.value = stored(CONVERTER_STORAGE);
		render();
	}

	var TOOLS = { converter: converterTool };

	function mountTools() {
		var roots = elements.article.querySelectorAll(".tool");

		elements.article.classList.toggle("wide", roots.length > 0);

		roots.forEach(function (root) {
			var tool = TOOLS[root.getAttribute("data-tool")];

			if (tool) {
				tool(root);
			}
		});
	}

	function parseSidebar(source) {
		var result = [];

		source.split("\n").forEach(function (line) {
			var item = line.match(/^\s+[-*]\s+\[([^\]]+)\]\(([^)\s]+)(?:\s+"([^"]*)")?\)/);
			var category = line.match(/^[-*]\s+(.*)$/);

			if (item && result.length) {
				result[result.length - 1].items.push({ title: item[1], path: normalize("wiki/" + item[2]).replace(/\.md$/i, ""), icon: item[3] });
			} else if (category) {
				result.push({ title: category[1].trim(), items: [] });
			}
		});

		return result;
	}

	function renderNav() {
		var html = '<div class="nav-indicator" id="nav-indicator"></div>';

		groups.forEach(function (group) {
			html += '<div class="nav-category">' + escapeHtml(group.title) + "</div>";

			group.items.forEach(function (item) {
				html += '<a class="nav-item" href="#/' + item.path + '" data-page="' + item.path + '">' + icon(item.icon) +
					"<span>" + escapeHtml(item.title) + "</span></a>";
			});
		});

		elements.nav.innerHTML = html;
	}

	function markActive(page) {
		var indicator = document.getElementById("nav-indicator");
		var active = null;

		elements.nav.querySelectorAll(".nav-item").forEach(function (item) {
			var matches = item.getAttribute("data-page") === page;

			item.classList.toggle("active", matches);

			if (matches) {
				active = item;
			}
		});

		if (!active) {
			indicator.style.opacity = "0";

			return;
		}

		indicator.style.opacity = "1";
		indicator.style.transform = "translateY(" + active.offsetTop + "px)";

		if (active.offsetTop < elements.nav.scrollTop || active.offsetTop + active.offsetHeight > elements.nav.scrollTop + elements.nav.clientHeight) {
			elements.nav.scrollTop = Math.max(active.offsetTop - elements.nav.clientHeight / 2, 0);
		}
	}

	function renderOutline() {
		var headings = elements.article.querySelectorAll("h2, h3");
		var html = headings.length > 1 ? '<div class="outline-title">On this page</div>' : "";

		if (headings.length > 1) {
			headings.forEach(function (heading) {
				var depth = heading.tagName === "H3" ? 3 : 2;
				var title = heading.firstChild ? heading.textContent.replace(/#$/, "") : "";

				html += '<a class="depth-' + depth + '" href="#/' + current.page + "@" + heading.id + '" data-id="' + heading.id + '">' + escapeHtml(title) + "</a>";
			});
		}

		elements.outline.innerHTML = html;
		updateOutline();
	}

	function updateOutline() {
		var top = elements.content.getBoundingClientRect().top + 24;
		var activeId = null;

		elements.article.querySelectorAll("h2, h3").forEach(function (heading) {
			if (heading.getBoundingClientRect().top <= top) {
				activeId = heading.id;
			}
		});

		elements.outline.querySelectorAll("a").forEach(function (link) {
			link.classList.toggle("active", link.getAttribute("data-id") === activeId);
		});
	}

	function renderPager(page) {
		var index = pages.findIndex(function (item) {
			return item.path === page;
		});
		var previous = index > 0 ? pages[index - 1] : null;
		var next = index !== -1 && index < pages.length - 1 ? pages[index + 1] : null;
		var html = "";

		if (previous) {
			html += '<a class="previous" href="#/' + previous.path + '"><small>Previous</small>' + escapeHtml(previous.title) + "</a>";
		}

		if (next) {
			html += '<a class="next" href="#/' + next.path + '"><small>Next</small>' + escapeHtml(next.title) + "</a>";
		}

		elements.pager.innerHTML = html;
	}

	function scrollToAnchor(anchor) {
		var target = anchor && document.getElementById(anchor);

		if (target) {
			elements.content.scrollTop = target.offsetTop - 12;
		} else {
			elements.content.scrollTop = 0;
		}
	}

	function showNotice(page, error) {
		var local = location.protocol === "file:";
		var message = local
			? "<p>Browsers do not let a page read other files when it is opened straight from disk. Serve the <code>docs</code> folder instead, for example with <code>python -m http.server</code>, and open the address it prints.</p>"
			: "<p>The page <code>" + escapeHtml(page) + ".md</code> could not be loaded (" + escapeHtml(String(error.message)) + ").</p>";

		elements.article.innerHTML = '<div class="notice"><h1>Page unavailable</h1>' + message + "</div>";
		elements.outline.innerHTML = "";
		elements.pager.innerHTML = "";
	}

	function show(page, anchor) {
		var base = page.indexOf("/") === -1 ? "" : page.slice(0, page.lastIndexOf("/") + 1);
		var samePage = current.page === page;

		current = { page: page, anchor: anchor };

		if (samePage) {
			scrollToAnchor(anchor);

			return;
		}

		markActive(page);

		load(page + ".md").then(function (source) {
			if (current.page !== page) {
				return;
			}

			elements.article.innerHTML = renderMarkdown(source, { base: base, page: page });
			elements.article.style.animation = "none";
			void elements.article.offsetWidth;
			elements.article.style.animation = "";

			var title = elements.article.querySelector("h1");
			var name = title ? title.textContent : page;

			mountTools();

			elements.subtitle.textContent = name;
			document.title = name + " · " + SITE;
			renderOutline();
			renderPager(page);
			scrollToAnchor(anchor);
		}).catch(function (error) {
			showNotice(page, error);
		});
	}

	function route() {
		var hash = decodeURIComponent(location.hash.replace(/^#\/?/, ""));
		var parts = hash.split("@");

		elements.rail.classList.remove("open");
		show(parts[0] || HOME, parts[1] || null);
	}

	function stripMarkdown(text) {
		return text.replace(/```[\s\S]*?```/g, function (block) {
			return block.replace(/```\w*/g, " ");
		}).replace(/!\[[^\]]*\]\([^)]*\)/g, " ").replace(/\[([^\]]+)\]\([^)]*\)/g, "$1").replace(/<!--.*?-->/g, " ")
			.replace(/^\|?\s*:?-{2,}.*$/gm, " ").replace(/[`*|>#]/g, " ").replace(/\s+/g, " ").trim();
	}

	function indexPage(item, source) {
		var sections = [];
		var title = item.title;
		var section = { page: item.path, pageTitle: title, heading: title, anchor: null, lines: [] };
		var fenced = false;
		var slugs = {};

		source.split("\n").forEach(function (line) {
			var heading = !fenced && line.match(/^(#{1,3})\s+(.*?)\s*#*$/);

			if (/^(```|~~~)/.test(line)) {
				fenced = !fenced;
			}

			if (!heading) {
				section.lines.push(line);

				return;
			}

			var slug = slugify(heading[2]) || "section";
			var count = slugs[slug] || 0;

			slugs[slug] = count + 1;
			sections.push(section);
			section = {
				page: item.path,
				pageTitle: title,
				heading: stripMarkdown(heading[2]),
				anchor: heading[1].length > 1 ? (count ? slug + "-" + count : slug) : null,
				lines: []
			};
		});

		sections.push(section);

		return sections.map(function (entry) {
			entry.text = stripMarkdown(entry.lines.join("\n"));
			entry.haystack = (entry.heading + " " + entry.text).toLowerCase();

			return entry;
		}).filter(function (entry) {
			return entry.text !== "" || entry.anchor;
		});
	}

	function buildIndex() {
		if (searchIndex) {
			return searchIndex;
		}

		searchIndex = Promise.all(pages.map(function (item) {
			return load(item.path + ".md").then(function (source) {
				return indexPage(item, source);
			}).catch(function () {
				return [];
			});
		})).then(function (lists) {
			return [].concat.apply([], lists);
		});

		return searchIndex;
	}

	function snippet(entry, terms) {
		var lower = entry.text.toLowerCase();
		var position = -1;

		terms.forEach(function (term) {
			var found = lower.indexOf(term);

			if (found !== -1 && (position === -1 || found < position)) {
				position = found;
			}
		});

		var start = Math.max(position - SNIPPET_BEFORE, 0);
		var text = (start > 0 ? "…" : "") + entry.text.slice(start, start + SNIPPET_BEFORE + SNIPPET_AFTER);
		var escaped = escapeHtml(text);

		terms.forEach(function (term) {
			var pattern = new RegExp("(" + term.replace(/[.*+?^${}()|[\]\\]/g, "\\$&") + ")", "ig");

			escaped = escaped.replace(pattern, "<mark>$1</mark>");
		});

		return escaped;
	}

	function search(query) {
		var terms = query.toLowerCase().split(/\s+/).filter(Boolean);

		if (!terms.length) {
			elements.results.hidden = true;

			return;
		}

		buildIndex().then(function (entries) {
			if (elements.input.value.trim().toLowerCase() !== terms.join(" ")) {
				return;
			}

			var matches = [];

			entries.forEach(function (entry) {
				var heading = entry.heading.toLowerCase();
				var score = 0;
				var every = terms.every(function (term) {
					if (entry.haystack.indexOf(term) === -1) {
						return false;
					}

					score += heading.indexOf(term) !== -1 ? 10 : 1;

					return true;
				});

				if (every) {
					matches.push({ entry: entry, score: score });
				}
			});

			matches.sort(function (left, right) {
				return right.score - left.score;
			});

			renderResults(matches.slice(0, RESULT_LIMIT), terms);
		});
	}

	function renderResults(matches, terms) {
		var html = "";

		matches.forEach(function (match) {
			var entry = match.entry;
			var href = "#/" + entry.page + (entry.anchor ? "@" + entry.anchor : "");

			html += '<a class="search-result" href="' + href + '"><div class="search-result-title">' + escapeHtml(entry.heading) +
				'<span class="search-result-page">' + escapeHtml(entry.pageTitle) + '</span></div><div class="search-result-text">' +
				snippet(entry, terms) + "</div></a>";
		});

		elements.results.innerHTML = html || '<div class="search-empty">Nothing matches that.</div>';
		elements.results.hidden = false;
		activeResult = -1;
	}

	function moveResult(step) {
		var results = elements.results.querySelectorAll(".search-result");

		if (!results.length) {
			return;
		}

		activeResult = (activeResult + step + results.length) % results.length;

		results.forEach(function (result, index) {
			result.classList.toggle("active", index === activeResult);
		});

		results[activeResult].scrollIntoView({ block: "nearest" });
	}

	function closeSearch() {
		elements.results.hidden = true;
		elements.input.blur();
	}

	function bindSearch() {
		elements.input.addEventListener("input", function () {
			search(elements.input.value.trim());
		});

		elements.input.addEventListener("focus", function () {
			buildIndex();
			search(elements.input.value.trim());
		});

		elements.input.addEventListener("keydown", function (event) {
			if (event.key === "ArrowDown" || event.key === "ArrowUp") {
				event.preventDefault();
				moveResult(event.key === "ArrowDown" ? 1 : -1);
			} else if (event.key === "Enter") {
				var results = elements.results.querySelectorAll(".search-result");
				var target = results[Math.max(activeResult, 0)];

				if (target) {
					location.hash = target.getAttribute("href");
					elements.input.value = "";
					closeSearch();
				}
			} else if (event.key === "Escape") {
				closeSearch();
			}
		});

		elements.results.addEventListener("click", function () {
			elements.input.value = "";
			closeSearch();
		});

		document.addEventListener("click", function (event) {
			if (!document.getElementById("search").contains(event.target)) {
				elements.results.hidden = true;
			}
		});

		document.addEventListener("keydown", function (event) {
			var typing = /^(INPUT|TEXTAREA)$/.test(document.activeElement.tagName);

			if (event.key === "/" && !typing) {
				event.preventDefault();
				elements.input.focus();
			}
		});
	}

	function bindCopy() {
		elements.article.addEventListener("click", function (event) {
			var button = event.target.closest(".copy");

			if (!button || !navigator.clipboard) {
				return;
			}

			navigator.clipboard.writeText(button.closest(".code").querySelector("code").textContent).then(function () {
				button.classList.add("done");
				button.innerHTML = icon("check");

				setTimeout(function () {
					button.classList.remove("done");
					button.innerHTML = icon("copy");
				}, 1400);
			});
		});
	}

	function start() {
		document.getElementById("brand-icon").innerHTML = icon("grid");
		document.getElementById("search-icon").innerHTML = icon("search");
		document.getElementById("nav-toggle").innerHTML = icon("menu");

		document.getElementById("nav-toggle").addEventListener("click", function () {
			elements.rail.classList.toggle("open");
		});

		elements.content.addEventListener("scroll", updateOutline, { passive: true });
		window.addEventListener("hashchange", route);
		window.addEventListener("resize", function () {
			markActive(current.page);
		});

		bindSearch();
		bindCopy();

		load(SIDEBAR).then(function (source) {
			groups = parseSidebar(source);

			groups.forEach(function (group) {
				pages = pages.concat(group.items);
			});

			renderNav();
			route();
		}).catch(function (error) {
			showNotice("wiki/sidebar", error);
		});
	}

	start();
})();
