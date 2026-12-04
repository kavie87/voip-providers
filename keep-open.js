// voip-provider-keep-open-start
(function () {
  var blockHide = false;
  document.addEventListener("mousedown", function (event) {
    var target = event.target;
    if (!target || !target.closest) {
      return;
    }
    if (target.closest("[data-dismiss='modal']")) {
      blockHide = false;
      return;
    }
    if (target.closest("table [class*='btn-table-'], select[name='voip_provider']")) {
      blockHide = true;
      window.setTimeout(function () {
        blockHide = false;
      }, 700);
    }
  }, true);
  if (window.jQuery) {
    jQuery(document).on("hide.voip-provider", ".modal", function (event) {
      if (blockHide) {
        event.preventDefault();
      }
    });
    jQuery(document).on("click.voip-provider", ".nav a.open-modal", function () {
      window.setTimeout(function () {
        if (!jQuery("#modal-dialog").length) {
          jQuery(".loading-wrapper").addClass("hide");
        }
        var waiting = document.getElementById("waiting");
        if (waiting) {
          waiting.style.display = "none";
        }
      }, 400);
    });
  }
  function hideWaiting() {
    if (!document.querySelector(".modal-backdrop")) {
      return;
    }
    var waiting = document.getElementById("waiting");
    if (!waiting || waiting.style.display === "none") {
      return;
    }
    waiting.style.display = "none";
  }
  var observer = new MutationObserver(hideWaiting);
  observer.observe(document.documentElement, { childList: true, subtree: true });
})();
// voip-provider-keep-open-end
